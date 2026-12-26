package com.trackapp.track

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        const val SMS_CHANNEL = "com.trackapp.track/sms"
        const val IMPORT_CHANNEL = "com.trackapp.track/import"
    }

    private var smsMethodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        smsMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SMS_CHANNEL,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    // Dart asks for this once its own handler is ready, so live
                    // delivery starts here and never earlier.
                    "drain_pending_sms" -> {
                        SmsReceiver.channel = channel
                        result.success(PendingSmsStore.drain(context))
                    }
                    else -> result.notImplemented()
                }
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            IMPORT_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "request_bulk_import" -> {
                    val months = call.argument<Int>("months")
                    val started = SmsImporter(context, flutterEngine.dartExecutor.binaryMessenger)
                        .import(months)
                    result.success(started)
                }
                "fetch_sms_range" -> {
                    val fromMillis = call.argument<Number>("fromMillis")?.toLong()
                    val toMillis = call.argument<Number>("toMillis")?.toLong()
                    val messages = SmsImporter(
                        context,
                        flutterEngine.dartExecutor.binaryMessenger,
                    ).fetchRange(fromMillis, toMillis)
                    result.success(messages)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        if (SmsReceiver.channel === smsMethodChannel) {
            SmsReceiver.channel = null
        }
        smsMethodChannel = null
        super.onDestroy()
    }
}
