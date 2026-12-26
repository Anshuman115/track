package com.trackapp.track

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

object PendingSmsStore {
    private const val PREFS_NAME = "track_pending_sms"
    private const val KEY_QUEUE = "queue"

    @Synchronized
    fun enqueue(context: Context, payload: Map<String, String>) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val queue = readQueue(prefs.getString(KEY_QUEUE, null))
        queue.put(JSONObject(payload))
        prefs.edit().putString(KEY_QUEUE, queue.toString()).commit()
    }

    @Synchronized
    fun drain(context: Context): List<Map<String, String>> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val queue = readQueue(prefs.getString(KEY_QUEUE, null))
        prefs.edit().remove(KEY_QUEUE).commit()

        return buildList {
            for (index in 0 until queue.length()) {
                val item = queue.optJSONObject(index) ?: continue
                val payload = mutableMapOf<String, String>()
                val keys = item.keys()
                while (keys.hasNext()) {
                    val key = keys.next()
                    payload[key] = item.optString(key)
                }
                add(payload)
            }
        }
    }

    private fun readQueue(raw: String?): JSONArray {
        if (raw.isNullOrBlank()) return JSONArray()
        return try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
    }
}
