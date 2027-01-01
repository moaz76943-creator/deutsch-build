package com.deutschbilarabi.app

import android.content.Context
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest
import kotlinx.coroutines.tasks.await
import java.util.UUID

/**
 * Play Integrity API handler (Classic request).
 * Designed for offline-first apps: requests token when network available,
 * falls back to local SecurityGuard checks otherwise.
 * Full verdict decoding requires backend; token can be cached locally for future use.
 *
 * Setup required:
 * 1. Enable Play Integrity API in Google Cloud Console.
 * 2. Link Cloud project in Play Console > App integrity.
 * 3. Pass cloud project number if using Standard API (this uses Classic for simplicity).
 */
class PlayIntegrityHandler(private val context: Context) {
    private val integrityManager = IntegrityManagerFactory.create(context)

    suspend fun requestIntegrityToken(nonce: String? = null): Map<String, Any?> {
        return try {
            val actualNonce = nonce ?: UUID.randomUUID().toString()
            val request = IntegrityTokenRequest.builder()
                .setNonce(actualNonce)
                .build()
            val response = integrityManager.requestIntegrityToken(request).await()
            mapOf(
                "success" to true,
                "token" to response.token(),
                "nonce" to actualNonce,
                "source" to "play_integrity"
            )
        } catch (e: Exception) {
            mapOf(
                "success" to false,
                "error" to (e.message ?: "unknown"),
                "fallback" to "local_only",
                "source" to "local"
            )
        }
    }
}
