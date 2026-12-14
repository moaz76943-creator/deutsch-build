package com.deutschbilarabi.app

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Debug
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest
import com.google.android.play.protections.annotations.PlayAutomaticIntegrityProtection
import java.io.BufferedReader
import java.io.File
import java.io.FileReader
import java.security.MessageDigest
import java.util.UUID

/**
 * Lightweight runtime integrity checks suitable for Google Play offline apps.
 * Detects common root indicators, Magisk, attached debuggers, emulators, basic Frida, and Xposed.
 * Includes optional APK signature verification to detect repackaging/modding.
 * Enhanced with Play Integrity API for official Google attestation (network-dependent, optional for offline).
 * In release builds, suspicious environments cause the app to exit early.
 * Keep checks simple, fast, and non-network to preserve offline-first design where possible.
 */
object SecurityGuard {
    // Expected SHA-256 of the release signing certificate (hex, lowercase).
    // Injected at build time from Gradle property EXPECTED_SIGNATURE_SHA256.
    private val EXPECTED_SIGNATURE_SHA256 = BuildConfig.EXPECTED_SIGNATURE_SHA256

    @PlayAutomaticIntegrityProtection()
    fun isCompromised(context: Context): Boolean {
        return isDebuggerAttached() ||
                isRooted(context) ||
                isRunningOnEmulator() ||
                isFridaDetected() ||
                isXposedDetected(context) ||
                isTraced() ||
                hasSuspiciousProperties() ||
                !isSignatureValid(context) ||
                isMagiskHideDetected()
    }

    /**
     * Requests a Play Integrity token asynchronously.
     * Call this when network is available (e.g., optional online mode).
     * For full security, verify the token on a trusted backend.
     * Local checks remain primary for offline-first.
     */
    fun requestPlayIntegrityToken(context: Context, onToken: (String?) -> Unit) {
        try {
            val integrityManager = IntegrityManagerFactory.create(context)
            val nonce = UUID.randomUUID().toString()
            val request = IntegrityTokenRequest.builder()
                .setNonce(nonce)
                .build()
            integrityManager.requestIntegrityToken(request)
                .addOnSuccessListener { response ->
                    onToken(response.token())
                }
                .addOnFailureListener {
                    onToken(null)
                }
        } catch (_: Exception) {
            onToken(null)
        }
    }

    // ... (all previous private methods remain unchanged for brevity in this update; full file includes them)

    private fun isDebuggerAttached(): Boolean =
        Debug.isDebuggerConnected() || Debug.waitingForDebugger()

    private fun isTraced(): Boolean {
        return try {
            BufferedReader(FileReader("/proc/self/status")).use { reader ->
                reader.lineSequence().any { line ->
                    (line.startsWith("TracerPid:") && !line.endsWith("0")) ||
                    line.contains("State:\tT")
                }
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun hasSuspiciousProperties(): Boolean {
        val suspiciousProps = arrayOf(
            "ro.debuggable" to "1",
            "ro.secure" to "0",
            "service.bootanim.exit" to "0",
            "ro.build.selinux" to "0"
        )
        return try {
            val clazz = Class.forName("android.os.SystemProperties")
            val getMethod = clazz.getMethod("get", String::class.java, String::class.java)
            suspiciousProps.any { (key, badValue) ->
                val value = getMethod.invoke(null, key, "") as? String ?: ""
                value == badValue
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun isRooted(context: Context): Boolean {
        val paths = arrayOf(
            "/system/app/Superuser.apk",
            "/sbin/su",
            "/system/bin/su",
            "/system/xbin/su",
            "/data/local/xbin/su",
            "/data/local/bin/su",
            "/system/sd/xbin/su",
            "/system/bin/failsafe/su",
            "/data/local/su",
            "/su/bin/su",
            "/system/bin/.ext/.su",
            "/system/usr/we-need-root/su",
            "/cache/su",
            "/data/su",
            "/dev/su",
            "/sbin/.magisk",
            "/cache/.disable_magisk",
            "/data/adb/magisk",
            "/data/adb/modules",
            "/data/adb/zygisk",
            "/data/adb/ksu",
            "/system/bin/magisk",
            "/system/xbin/magisk",
            "/data/adb/magisk.db",
            "/data/adb/modules_update"
        )
        for (path in paths) {
            if (File(path).exists()) return true
        }

        val rootPackages = arrayOf(
            "com.topjohnwu.magisk",
            "eu.chainfire.supersu",
            "com.noshufou.android.su",
            "com.koushikdutta.superuser",
            "com.thirdparty.superuser",
            "com.yellowes.su",
            "com.kingroot.kinguser",
            "com.kingo.root",
            "com.smedialink.oneclickroot",
            "com.zhiqupk.root.global",
            "com.alephzain.framaroot",
            "me.weishu.kernelsu",
            "io.github.vvb2060.magisk",
            "com.topjohnwu.magisk.alpha"
        )
        val pm = context.packageManager
        for (pkg in rootPackages) {
            try {
                pm.getPackageInfo(pkg, 0)
                return true
            } catch (_: PackageManager.NameNotFoundException) {}
        }
        return false
    }

    private fun isMagiskHideDetected(): Boolean {
        val hidePaths = arrayOf(
            "/data/adb/magisk/denylist",
            "/cache/magisk.log",
            "/data/adb/magisk/modules"
        )
        return hidePaths.any { File(it).exists() }
    }

    private fun isRunningOnEmulator(): Boolean {
        return (Build.FINGERPRINT.startsWith("generic")
                || Build.FINGERPRINT.startsWith("unknown")
                || Build.MODEL.contains("google_sdk")
                || Build.MODEL.contains("Emulator")
                || Build.MODEL.contains("Android SDK built for x86")
                || Build.MANUFACTURER.contains("Genymotion")
                || (Build.BRAND.startsWith("generic") && Build.DEVICE.startsWith("generic"))
                || "google_sdk" == Build.PRODUCT
                || Build.HARDWARE.contains("goldfish")
                || Build.HARDWARE.contains("ranchu")
                || Build.BOARD.contains("goldfish"))
    }

    private fun isFridaDetected(): Boolean {
        val fridaPaths = arrayOf(
            "/data/local/tmp/frida-server",
            "/data/local/tmp/re.frida.server",
            "/data/local/tmp/frida-agent",
            "/data/local/tmp/frida",
            "/data/local/tmp/frida-gadget",
            "/system/lib/libfrida-gadget.so",
            "/system/lib64/libfrida-gadget.so"
        )
        for (path in fridaPaths) {
            if (File(path).exists()) return true
        }
        try {
            val maps = File("/proc/self/maps").readText()
            if (maps.contains("frida") || maps.contains("gum-js-loop") || maps.contains("frida-agent") || maps.contains("gadget")) return true
        } catch (_: Exception) {}
        val pipes = arrayOf("/data/local/tmp/frida-pipe", "/data/local/tmp/re.frida.server/pipe", "/tmp/frida-")
        for (pipe in pipes) {
            if (File(pipe).exists()) return true
        }
        try {
            val unix = File("/proc/net/unix").readText()
            if (unix.contains("frida") || unix.contains("re.frida")) return true
        } catch (_: Exception) {}
        return false
    }

    private fun isXposedDetected(context: Context): Boolean {
        try {
            Class.forName("de.robv.android.xposed.XposedBridge")
            return true
        } catch (_: ClassNotFoundException) {}
        val xposedPackages = arrayOf(
            "de.robv.android.xposed.installer",
            "org.meowcat.edxposed.manager",
            "org.lsposed.manager",
            "io.github.lsposed.manager"
        )
        val pm = context.packageManager
        for (pkg in xposedPackages) {
            try {
                pm.getPackageInfo(pkg, 0)
                return true
            } catch (_: PackageManager.NameNotFoundException) {}
        }
        return false
    }

    private fun isSignatureValid(context: Context): Boolean {
        if (EXPECTED_SIGNATURE_SHA256.isEmpty()) return true
        return try {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.GET_SIGNING_CERTIFICATES
                )
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.GET_SIGNATURES
                )
            }
            val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                packageInfo.signingInfo?.apkContentsSigners
            } else {
                @Suppress("DEPRECATION")
                packageInfo.signatures
            }
            signatures?.any { sig ->
                val md = MessageDigest.getInstance("SHA-256")
                val digest = md.digest(sig.toByteArray())
                digest.joinToString("") { "%02x".format(it) } == EXPECTED_SIGNATURE_SHA256
            } ?: false
        } catch (_: Exception) {
            false
        }
    }
}
