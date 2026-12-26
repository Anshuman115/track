package com.trackapp.track

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class SmsReceiver : BroadcastReceiver() {
    companion object {
        @Volatile
        var channel: MethodChannel? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return

        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        if (messages.isNullOrEmpty()) return

        val grouped = messages.groupBy { it.originatingAddress ?: "" }

        for ((sender, parts) in grouped) {
            val body = parts.joinToString("") { it.messageBody }
            val timestampMillis = parts.first().timestampMillis
            val datetime = formatDatetime(timestampMillis)

            val payload = mapOf(
                "sender" to sender,
                "body" to body,
                "datetime" to datetime,
                "source" to "sms",
            )

            val liveChannel = channel
            if (liveChannel != null) {
                try {
                    liveChannel.invokeMethod("sms_received", payload)
                    continue
                } catch (_: Exception) {
                }
            }

            PendingSmsStore.enqueue(context, payload)
        }
    }

    private fun formatDatetime(millis: Long): String {
        val fmt = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
        return fmt.format(Date(millis))
    }
}
