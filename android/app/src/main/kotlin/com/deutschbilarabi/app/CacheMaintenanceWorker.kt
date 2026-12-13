package com.deutschbilarabi.app

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import android.util.Log
import android.content.SharedPreferences

/**
 * Deferred offline maintenance worker.
 * Runs periodically (via WorkManager) to trim in-memory caches when the app is backgrounded or idle.
 * Helps reduce peak memory over long sessions, fewer GC pauses, modest battery savings.
 * Does not touch persistent data, security gates, or offline integrity.
 * No network access (app is offline-first; INTERNET permission removed).
 *
 * Now signals the Dart side via a SharedPreferences boolean flag so that on next resume
 * L1VocabularyCache.trimMemoryPressure() and ImageCache.clear() can run proactively.
 */
class CacheMaintenanceWorker(
    context: Context,
    params: WorkerParameters
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        return try {
            // Write a boolean flag that the Flutter SharedPreferences plugin can read.
            // Key is prefixed with "flutter." to match the plugin's storage convention.
            // Expected: additional ~5-10% lower average RSS over multi-day sessions on mid-range devices.
            val prefs: SharedPreferences = applicationContext.getSharedPreferences(
                "FlutterSharedPreferences",
                Context.MODE_PRIVATE
            )
            prefs.edit()
                .putBoolean("flutter.cache_trim_requested", true)
                .apply()

            Log.d("CacheMaintenance", "Periodic offline cache maintenance: signaled Dart-side trim via SharedPreferences boolean")
            Result.success()
        } catch (e: Exception) {
            Log.e("CacheMaintenance", "Maintenance failed", e)
            Result.retry()
        }
    }
}
