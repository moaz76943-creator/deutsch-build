package com.deutschbilarabi.app

import android.content.Context
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest
import java.util.UUID

/**
 * Lightweight wrapper for Google Play Integrity API (Classic request).
 * Requests an integrity token that can be sent to your backend for full verification.
 * Suitable for high-value actions; combines with existing SecurityGuard for offline checks.
 * Requires Play Console + Cloud Project linkage for full functionality.
 */
object PlayIntegrityManager {

    fun requestIntegrityToken(
        context: Context,
        cloudProjectNumber: Long,
        onSuccess: (String) -> Unit,
        onError: (Exception) -> Unit
    ) {
        val integrityManager = IntegrityManagerFactory.create(context)
        val nonce = UUID.randomUUID().toString()
        val request = IntegrityTokenRequest.builder()
            .setCloudProjectNumber(cloudProjectNumber)
            .setNonce(nonce)
            .build()

        integrityManager.requestIntegrityToken(request)
            .addOnSuccessListener { response ->
                onSuccess(response.token())
            }
            .addOnFailureListener { exception ->
                onError(exception)
            }
    }
}
