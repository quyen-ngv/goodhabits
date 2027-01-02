package com.luxofons.socius

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.WallpaperManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import android.util.Log
import java.io.File
import java.util.Calendar
import java.util.concurrent.Executors

/**
 * The picture on the lock screen. The app draws it in layers (the scenery
 * and the companion for each part of the day, the words for the next days);
 * here they are put together and set again when the part of the day or the
 * day changes, without the app being opened.
 */
object LockScreen {
    private const val FILE = "lock_screen"
    private const val FOLDER = "lock_screen"
    private const val REQUEST = 7301

    /** The hours a part of the day begins at, and midnight. */
    private val TURNS = intArrayOf(0, 5, 11, 17, 21)

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    private fun folder(context: Context) = File(context.filesDir, FOLDER)

    fun isOn(context: Context) = prefs(context).getBoolean("on", false)

    fun canSet(context: Context): Boolean {
        val manager = WallpaperManager.getInstance(context)
        return manager.isWallpaperSupported && manager.isSetWallpaperAllowed
    }

    /** Keeps the layers and shows the picture for now. */
    @Synchronized
    fun save(context: Context, args: Map<String, Any?>): Boolean {
        if (!canSet(context)) return false
        val folder = folder(context).apply { mkdirs() }
        fun keep(key: String, prefix: String) {
            (args[key] as? Map<*, *>)?.forEach { (name, bytes) ->
                // Names are parts of the day and day keys, nothing else.
                if (name is String && bytes is ByteArray && name.all { it.isLetterOrDigit() || it == '-' }) {
                    File(folder, "$prefix$name.png").writeBytes(bytes)
                }
            }
        }
        // Days gone by are never shown again.
        folder.listFiles { file -> file.name.startsWith("day_") }?.forEach { it.delete() }
        keep("backs", "back_")
        keep("companions", "companion_")
        keep("days", "day_")
        prefs(context).edit()
            .putBoolean("on", true)
            .putInt("width", (args["width"] as? Number)?.toInt() ?: 0)
            .putInt("height", (args["height"] as? Number)?.toInt() ?: 0)
            .apply()
        scheduleNext(context)
        return show(context)
    }

    /** Takes ours away; the home screen's picture is on the lock screen then. */
    @Synchronized
    fun clear(context: Context) {
        val wasOn = isOn(context)
        prefs(context).edit().clear().apply()
        context.getSystemService(AlarmManager::class.java).cancel(turn(context))
        folder(context).deleteRecursively()
        if (wasOn) WallpaperManager.getInstance(context).clear(WallpaperManager.FLAG_LOCK)
    }

    /** Puts the picture for this moment on the lock screen. */
    @Synchronized
    fun show(context: Context): Boolean {
        if (!isOn(context)) return false
        val picture = compose(context) ?: return false
        return try {
            WallpaperManager.getInstance(context)
                .setBitmap(picture, null, false, WallpaperManager.FLAG_LOCK) != 0
        } catch (e: Exception) {
            Log.w("LockScreen", "The picture was not set", e)
            false
        } finally {
            picture.recycle()
        }
    }

    private fun compose(context: Context): Bitmap? {
        val width = prefs(context).getInt("width", 0)
        val height = prefs(context).getInt("height", 0)
        if (width <= 0 || height <= 0) return null
        val now = Calendar.getInstance()
        val phase = when (now.get(Calendar.HOUR_OF_DAY)) {
            in 5..10 -> "morning"
            in 11..16 -> "day"
            in 17..20 -> "evening"
            else -> "night"
        }
        val back = read(context, "back_$phase") ?: return null
        val picture = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(picture)
        canvas.drawColor(Color.BLACK)
        val paint = Paint(Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(back, null, Rect(0, 0, width, height), paint)
        back.recycle()
        read(context, "companion_$phase")?.let { companion ->
            // As `lockCompanionBox` on the Dart side: standing at its foot.
            val box = RectF(width * 0.2f, height * 0.745f, width * 0.8f, height * 0.925f)
            val scale = minOf(box.width() / companion.width, box.height() / companion.height)
            val half = companion.width * scale / 2
            canvas.drawBitmap(
                companion,
                null,
                RectF(
                    box.centerX() - half,
                    box.bottom - companion.height * scale,
                    box.centerX() + half,
                    box.bottom,
                ),
                paint,
            )
            companion.recycle()
        }
        val day = "%04d-%02d-%02d".format(
            java.util.Locale.ROOT,
            now.get(Calendar.YEAR),
            now.get(Calendar.MONTH) + 1,
            now.get(Calendar.DAY_OF_MONTH),
        )
        // After days without the app there are no words; better none than old ones.
        read(context, "day_$day")?.let { words ->
            canvas.drawBitmap(words, null, Rect(0, 0, width, height), paint)
            words.recycle()
        }
        return picture
    }

    private fun read(context: Context, name: String): Bitmap? =
        File(folder(context), "$name.png").takeIf { it.exists() }
            ?.let { BitmapFactory.decodeFile(it.path) }

    /** Comes back when the next part of the day begins, or the next day. */
    fun scheduleNext(context: Context) {
        val now = Calendar.getInstance()
        val next = (TURNS.map { hour -> hour to 0 } + (TURNS[0] to 1))
            .map { (hour, days) ->
                (now.clone() as Calendar).apply {
                    add(Calendar.DAY_OF_YEAR, days)
                    set(Calendar.HOUR_OF_DAY, hour)
                    set(Calendar.MINUTE, 0)
                    set(Calendar.SECOND, 5)
                    set(Calendar.MILLISECOND, 0)
                }.timeInMillis
            }
            .first { it > now.timeInMillis }
        // A few minutes late is fine, so no exact alarm is spent on it.
        context.getSystemService(AlarmManager::class.java)
            .setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, turn(context))
    }

    private fun turn(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        REQUEST,
        Intent(context, LockScreenReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

/** The next part of the day, a restart, or another time zone. */
class LockScreenReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!LockScreen.isOn(context)) return
        val pending = goAsync()
        worker.execute {
            try {
                LockScreen.show(context)
                LockScreen.scheduleNext(context)
            } catch (e: Exception) {
                Log.w("LockScreen", "The picture was not changed", e)
            } finally {
                pending.finish()
            }
        }
    }

    private companion object {
        val worker = Executors.newSingleThreadExecutor()
    }
}
