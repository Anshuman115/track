package com.trackapp.track

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class SmsImporter(
    private val context: Context,
    private val messenger: BinaryMessenger,
) {
    companion object {
        private const val BATCH_SIZE = 200

        fun hasSmsPermission(context: Context): Boolean =
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.READ_SMS,
            ) == PackageManager.PERMISSION_GRANTED
    }

    private val executor: ExecutorService = Executors.newSingleThreadExecutor()

    fun import(months: Int?): Boolean {
        if (!hasSmsPermission(context)) return false

        executor.execute {
            val channel = MethodChannel(messenger, MainActivity.IMPORT_CHANNEL)
            val mainHandler = Handler(Looper.getMainLooper())
            val fmt = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
            val cutoffMillis = months?.let { selectedMonths ->
                Calendar.getInstance().apply {
                    add(Calendar.MONTH, -selectedMonths)
                }.timeInMillis
            }

            val projection = arrayOf(
                Telephony.Sms.ADDRESS,
                Telephony.Sms.BODY,
                Telephony.Sms.DATE,
            )
            val selection = cutoffMillis?.let { "${Telephony.Sms.DATE} >= ?" }
            val selectionArgs = cutoffMillis?.let { arrayOf(it.toString()) }

            val cursor = context.contentResolver.query(
                Telephony.Sms.Inbox.CONTENT_URI,
                projection,
                selection,
                selectionArgs,
                "${Telephony.Sms.DATE} DESC",
            ) ?: return@execute

            val total = cursor.count
            var offset = 0
            val batch = mutableListOf<Map<String, String>>()

            if (total == 0) {
                mainHandler.post {
                    channel.invokeMethod(
                        "bulk_sms_batch",
                        mapOf(
                            "messages" to emptyList<Map<String, String>>(),
                            "total" to 0,
                            "offset" to 0,
                            "done" to true,
                        ),
                    )
                }
                return@execute
            }

            cursor.use { c ->
                val addrIdx = c.getColumnIndex(Telephony.Sms.ADDRESS)
                val bodyIdx = c.getColumnIndex(Telephony.Sms.BODY)
                val dateIdx = c.getColumnIndex(Telephony.Sms.DATE)

                while (c.moveToNext()) {
                    val sender = c.getString(addrIdx) ?: ""
                    val body = c.getString(bodyIdx) ?: ""
                    val datetime = fmt.format(Date(c.getLong(dateIdx)))

                    batch.add(mapOf("sender" to sender, "body" to body, "datetime" to datetime))

                    if (batch.size == BATCH_SIZE) {
                        val done = (offset + BATCH_SIZE) >= total
                        val payload = mapOf(
                            "messages" to batch.toList(),
                            "total" to total,
                            "offset" to offset,
                            "done" to done,
                        )
                        mainHandler.post {
                            channel.invokeMethod("bulk_sms_batch", payload)
                        }
                        offset += batch.size
                        batch.clear()
                    }
                }

                if (batch.isNotEmpty()) {
                    val payload = mapOf(
                        "messages" to batch.toList(),
                        "total" to total,
                        "offset" to offset,
                        "done" to true,
                    )
                    mainHandler.post {
                        channel.invokeMethod("bulk_sms_batch", payload)
                    }
                }
            }
        }
        executor.shutdown()
        return true
    }

    fun fetchRange(fromMillis: Long?, toMillis: Long?): List<Map<String, String>> {
        if (!hasSmsPermission(context)) return emptyList()

        val fmt = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US)
        val projection = arrayOf(
            Telephony.Sms.ADDRESS,
            Telephony.Sms.BODY,
            Telephony.Sms.DATE,
        )
        val clauses = mutableListOf<String>()
        val args = mutableListOf<String>()
        if (fromMillis != null) {
            clauses.add("${Telephony.Sms.DATE} >= ?")
            args.add(fromMillis.toString())
        }
        if (toMillis != null) {
            clauses.add("${Telephony.Sms.DATE} <= ?")
            args.add(toMillis.toString())
        }
        val selection = clauses.takeIf { it.isNotEmpty() }?.joinToString(" AND ")
        val selectionArgs = args.takeIf { it.isNotEmpty() }?.toTypedArray()

        val cursor = context.contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            "${Telephony.Sms.DATE} ASC",
        ) ?: return emptyList()

        val messages = mutableListOf<Map<String, String>>()
        cursor.use { c ->
            val addrIdx = c.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIdx = c.getColumnIndex(Telephony.Sms.BODY)
            val dateIdx = c.getColumnIndex(Telephony.Sms.DATE)

            while (c.moveToNext()) {
                val sender = c.getString(addrIdx) ?: ""
                val body = c.getString(bodyIdx) ?: ""
                val datetime = fmt.format(Date(c.getLong(dateIdx)))
                messages.add(mapOf("sender" to sender, "body" to body, "datetime" to datetime))
            }
        }
        return messages
    }
}
