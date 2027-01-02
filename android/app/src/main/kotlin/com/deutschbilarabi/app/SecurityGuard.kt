package com.deutschbilarabi.app

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Debug
import com.google.android.play.protections.annotations.PlayAutomaticIntegrityProtection
import java.io.BufferedReader
import java.io.File
import java.io.FileReader
import java.net.InetSocketAddress
import java.net.Socket
import java.security.MessageDigest

/**
 * Lightweight runtime integrity checks suitable for Google Play offline apps.
 * Detects common root indicators, Magisk, Zygisk, KernelSU, APatch, attached debuggers,
 * emulators, advanced Frida, Xposed, and common modding tools.
 * Includes APK signature verification to detect repackaging/modding.
 * In release builds, suspicious environments cause the app to exit early.
 * Keep checks simple, fast, and non-network to preserve offline-first design.
 * Key methods annotated for enhanced Google Play Automatic Integrity Protection / anti-tamper.
 * Enhanced Frida detection: default port 27042, process names, maps, pipes, unix sockets.
 * Added detection for Lucky Patcher, GameGuardian, and other common RE/modding packages.
 * This version adds more modern root indicators and stronger anti-debug signals.
 */
object SecurityGuard {
    // Expected SHA-256 of the release signing certificate (hex, lowercase).
    // Injected at build time from Gradle property EXPECTED_SIGNATURE_SHA256.
    private val EXPECTED_SIGNATURE_SHA256 = BuildConfig.EXPECTED_SIGNATURE_SHA256

    @PlayAutomaticIntegrityProtection
    fun isCompromised(context: Context): Boolean {
        return isDebuggerAttached() ||
                isRooted(context) ||
                isRunningOnEmulator() ||
                isFridaDetected() ||
                isXposedDetected(context) ||
                isTraced() ||
                hasSuspiciousProperties() ||
                !isSignatureValid(context) ||
                isMagiskHideDetected() ||
                isModdingToolsDetected(context) ||
                isAdvancedRootDetected() ||
                isDebuggerPortOpen()
    }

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
            "ro.build.selinux" to "0",
            "ro.boot.verifiedbootstate" to "orange",
            "ro.boot.flash.locked" to "0",
            "ro.boot.vbmeta.device_state" to "unlocked"
        )
        return try {
            val clazz = Class.forName("android.os.SystemProperties")
            val getMethod = clazz.getMethod("get", String::class.java, String::class.java)
            suspiciousProps.any { (key, badValue) ->
                val value = getMethod.invoke(null, key, "") as? String ?: ""
                value.equals(badValue, ignoreCase = true)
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
            "/data/adb/modules_update",
            "/data/adb/ap",
            "/data/adb/apatch",
            "/system/bin/apatch",
            "/data/adb/ksud",
            "/data/adb/ksu/bin/ksud"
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
            "com.topjohnwu.magisk.alpha",
            "io.github.tiann.magisk",
            "com.android.su",
            "org.lsposed.manager"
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

    private fun isAdvancedRootDetected(): Boolean {
        // Additional Magisk / Zygisk / APatch / KernelSU indicators
        val advancedPaths = arrayOf(
            "/data/adb/zygisk",
            "/data/adb/modules/.core",
            "/data/adb/post-fs-data.d",
            "/data/adb/service.d",
            "/data/adb/magisk/busybox",
            "/system/etc/init/magisk.rc",
            "/data/adb/apatch/apatch"
        )
        return advancedPaths.any { File(it).exists() }
    }

    private fun isMagiskHideDetected(): Boolean {
        val hidePaths = arrayOf(
            "/data/adb/magisk/denylist",
            "/cache/magisk.log",
            "/data/adb/magisk/modules",
            "/data/adb/magisk/denylist.db"
        )
        return hidePaths.any { File(it).exists() }
    }

    private fun isRunningOnEmulator(): Boolean {
        val fingerprint = Build.FINGERPRINT.lowercase()
        val model = Build.MODEL.lowercase()
        val manufacturer = Build.MANUFACTURER.lowercase()
        val brand = Build.BRAND.lowercase()
        val device = Build.DEVICE.lowercase()
        val product = Build.PRODUCT.lowercase()
        val hardware = Build.HARDWARE.lowercase()
        val board = Build.BOARD.lowercase()

        return fingerprint.startsWith("generic") ||
                fingerprint.startsWith("unknown") ||
                model.contains("google_sdk") ||
                model.contains("emulator") ||
                model.contains("android sdk built for x86") ||
                manufacturer.contains("genymotion") ||
                (brand.startsWith("generic") && device.startsWith("generic")) ||
                product == "google_sdk" ||
                hardware.contains("goldfish") ||
                hardware.contains("ranchu") ||
                hardware.contains("qemu") ||
                board.contains("goldfish") ||
                board.contains("unknown") ||
                Build.FINGERPRINT.contains("test-keys")
    }

    private fun isDebuggerPortOpen(): Boolean {
        // Common debug / Frida / gdb ports
        val ports = intArrayOf(23946, 27042, 27043, 5037, 5555)
        for (port in ports) {
            try {
                Socket().use { socket ->
                    socket.connect(InetSocketAddress("127.0.0.1", port), 100)
                    return true
                }
            } catch (_: Exception) {}
        }
        return false
    }

    private fun isFridaDetected(): Boolean {
        // 1. Common Frida paths / gadgets
        val fridaPaths = arrayOf(
            "/data/local/tmp/frida-server",
            "/data/local/tmp/re.frida.server",
            "/data/local/tmp/frida-agent",
            "/data/local/tmp/frida",
            "/data/local/tmp/frida-gadget",
            "/system/lib/libfrida-gadget.so",
            "/system/lib64/libfrida-gadget.so",
            "/data/local/tmp/frida-server64",
            "/data/local/tmp/frida-agent-64"
        )
        for (path in fridaPaths) {
            if (File(path).exists()) return true
        }

        // 2. Memory maps
        try {
            val maps = File("/proc/self/maps").readText()
            if (maps.contains("frida") || maps.contains("gum-js-loop") || maps.contains("frida-agent") || maps.contains("gadget") || maps.contains("frida-server")) return true
        } catch (_: Exception) {}

        // 3. Pipes and unix sockets
        val pipes = arrayOf("/data/local/tmp/frida-pipe", "/data/local/tmp/re.frida.server/pipe", "/tmp/frida-")
        for (pipe in pipes) {
            if (File(pipe).exists()) return true
        }
        try {
            val unix = File("/proc/net/unix").readText()
            if (unix.contains("frida") || unix.contains("re.frida")) return true
        } catch (_: Exception) {}

        // 4. Default Frida port (27042) on localhost — quick non-blocking check
        try {
            Socket().use { socket ->
                socket.connect(InetSocketAddress("127.0.0.1", 27042), 150)
                return true
            }
        } catch (_: Exception) {}

        // 5. Scan /proc for suspicious process names (frida-server, etc.)
        try {
            File("/proc").listFiles()?.forEach { procDir ->
                if (procDir.isDirectory && procDir.name.all { it.isDigit() }) {
                    val cmdline = File(procDir, "cmdline")
                    if (cmdline.exists()) {
                        val cmd = cmdline.readText().lowercase()
                        if (cmd.contains("frida") || cmd.contains("frida-server") || cmd.contains("frida-agent") || cmd.contains("gum-js")) {
                            return true
                        }
                    }
                }
            }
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
            "io.github.lsposed.manager",
            "org.lsposed.lspatch"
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

    @PlayAutomaticIntegrityProtection(loadAtStartup = true)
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
                digest.joinToString("") { "%02x".format(it) } == EXPECTED_SIGNATURE_SHA256.lowercase()
            } ?: false
        } catch (_: Exception) {
            false
        }
    }

    /**
     * Detects common reverse-engineering and modding tools that facilitate app cracking,
     * memory editing, or patching. Helps prevent data theft and unauthorized modifications.
     */
    @PlayAutomaticIntegrityProtection
    private fun isModdingToolsDetected(context: Context): Boolean {
        val moddingPackages = arrayOf(
            "com.chelpus.lackypatch",
            "com.dimonvideo.luckypatcher",
            "com.android.vending.billing.InAppBillingService.LUCK",
            "com.android.vending.billing.InAppBillingService.LOCK",
            "com.cih.game_cih",
            "org.sbtools.gamehack",
            "com.gamecih2",
            "com.gamecih",
            "com.speedsoftware.rootexplorer",
            "com.jrummy.root.browserfree",
            "com.jrummy.busybox.installer",
            "com.zachspong.temprootremovejb",
            "com.ramdroid.appquarantine",
            "eu.chainfire.adbd",
            "com.koushikdutta.rommanager",
            "com.koushikdutta.rommanager.license",
            "com.android.vending.billing.InAppBillingService.COIN",
            "com.chelpus.luckypatcher",
            "catch_.me_.if_.you_.can_",
            "com.blackmartalpha",
            "org.blackmart.market",
            "com.allinone.free",
            "com.repodroid.app",
            "org.creeplays.hack",
            "com.baseappfull.fwd",
            "com.zmapp",
            "com.dv.marketmod.installer",
            "org.mobilism.android",
            "com.android.wp.net.log",
            "com.android.camera.update",
            "cc.madkite.freedom",
            "com.solohsu.android.edxp.manager",
            "org.meowcat.edxposed.manager",
            "com.xmodgame",
            "com.cih.gamecih",
            "com.charles.lpoqasert",
            "catch_.me_.if_.you_.can_",
            "com.dv.marketmod.installer",
            "com.android.vending.billing.InAppBillingService.LUCK",
            "com.github.nickseven.gamemod"
        )
        val pm = context.packageManager
        for (pkg in moddingPackages) {
            try {
                pm.getPackageInfo(pkg, 0)
                return true
            } catch (_: PackageManager.NameNotFoundException) {}
        }
        return false
    }
}
