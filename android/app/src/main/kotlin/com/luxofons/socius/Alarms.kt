package com.luxofons.socius

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

/**
 * The alarms the user set on items, kept here so they can be set again
 * after the phone restarts and after each one rings.
 */
object AlarmStore {
    private const val FILE = "alarms"
    private const val PREFIX = "alarm_"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun save(context: Context, taskId: Int, alarm: JSONObject) =
        prefs(context).edit().putString(PREFIX + taskId, alarm.toString()).apply()

    fun remove(context: Context, taskId: Int) =
        prefs(context).edit().remove(PREFIX + taskId).apply()

    fun find(context: Context, taskId: Int): JSONObject? =
        prefs(context).getString(PREFIX + taskId, null)?.let {
            try {
                JSONObject(it)
            } catch (_: Exception) {
                null
            }
        }

    fun taskIds(context: Context): List<Int> =
        prefs(context).all.keys
            .filter { it.startsWith(PREFIX) }
            .mapNotNull { it.removePrefix(PREFIX).toIntOrNull() }
}

/** Sets the system alarm for the next time each item is due. */
object AlarmScheduler {
    const val EXTRA_TASK = "alarm_task"
    const val EXTRA_KIND = "alarm_kind"

    /** The alarm of an item, at its time. */
    const val KIND_RING = 0

    /** A few minutes after an alarm was turned off: ask whether they are up. */
    const val KIND_ASK = 1

    /** Nobody answered the question: ring once more. */
    const val KIND_RING_AGAIN = 2

    const val ACTION_AWAKE = "com.luxofons.socius.AWAKE"

    fun set(
        context: Context,
        taskId: Int,
        title: String,
        body: String,
        channelName: String,
        minutes: Int,
        weekdays: Int,
        skipDays: List<String>,
        onDay: String? = null,
    ) {
        AlarmStore.save(
            context,
            taskId,
            JSONObject()
                .put("title", title)
                .put("body", body)
                .put("channelName", channelName)
                .put("minutes", minutes)
                .put("weekdays", weekdays)
                .put("skipDays", JSONArray(skipDays))
                // One day only, as yyyy-MM-dd, for an item with a day of its own.
                .put("onDay", onDay ?: ""),
        )
        scheduleNext(context, taskId)
    }

    /**
     * Takes the alarm of an item away. With [keepsCheck] a question that is
     * still to be asked stays, with what it needs to ring once more.
     */
    fun cancel(context: Context, taskId: Int, keepsCheck: Boolean = false) {
        manager(context).cancel(pending(context, taskId, KIND_RING))
        val alarm = AlarmStore.find(context, taskId)
        if (keepsCheck && alarm != null && alarm.optBoolean("checking")) {
            AlarmStore.save(context, taskId, alarm.put("ended", true))
            return
        }
        AlarmStore.remove(context, taskId)
        cancelCheck(context, taskId)
    }

    /** After a restart the system has forgotten every alarm. */
    fun rescheduleAll(context: Context) =
        AlarmStore.taskIds(context).forEach { scheduleNext(context, it) }

    fun scheduleNext(context: Context, taskId: Int) {
        val alarm = AlarmStore.find(context, taskId) ?: return
        val at = nextTime(alarm, System.currentTimeMillis()) ?: return
        setExact(context, at, pending(context, taskId, KIND_RING))
    }

    /** Asks in [askAfterSeconds] whether the user is up, with these words. */
    fun scheduleCheck(
        context: Context,
        taskId: Int,
        title: String,
        body: String,
        action: String,
        askAfterSeconds: Int,
        ringAfterSeconds: Int,
    ) {
        val alarm = AlarmStore.find(context, taskId) ?: return
        AlarmStore.save(
            context,
            taskId,
            alarm
                .put("askTitle", title)
                .put("askBody", body)
                .put("askAction", action)
                .put("ringAfterSeconds", ringAfterSeconds)
                .put("checking", true),
        )
        setExact(
            context,
            System.currentTimeMillis() + askAfterSeconds * 1000L,
            pending(context, taskId, KIND_ASK),
        )
    }

    fun cancelCheck(context: Context, taskId: Int) {
        manager(context).cancel(pending(context, taskId, KIND_ASK))
        manager(context).cancel(pending(context, taskId, KIND_RING_AGAIN))
        context.getSystemService(NotificationManager::class.java).cancel(askId(taskId))
        val alarm = AlarmStore.find(context, taskId) ?: return
        if (alarm.optBoolean("ended")) {
            // It was kept only for this question.
            AlarmStore.remove(context, taskId)
        } else if (alarm.optBoolean("checking")) {
            AlarmStore.save(context, taskId, alarm.put("checking", false))
        }
    }

    fun setExact(context: Context, at: Long, operation: PendingIntent) {
        val manager = manager(context)
        try {
            // An alarm clock is let through battery saving and Doze.
            manager.setAlarmClock(
                AlarmManager.AlarmClockInfo(at, showApp(context)),
                operation,
            )
        } catch (_: SecurityException) {
            // Without the right to ring on the minute, a little late is
            // better than not at all.
            if (Build.VERSION.SDK_INT >= 23) {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, operation)
            } else {
                manager.set(AlarmManager.RTC_WAKEUP, at, operation)
            }
        }
    }

    fun pending(context: Context, taskId: Int, kind: Int): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            taskId * 10 + kind,
            Intent(context, AlarmReceiver::class.java)
                .putExtra(EXTRA_TASK, taskId)
                .putExtra(EXTRA_KIND, kind),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    fun askId(taskId: Int) = 5_000_000 + taskId

    private fun manager(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun showApp(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        1,
        Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** The next moment after [now] on a chosen weekday that is not a rest day. */
    private fun nextTime(alarm: JSONObject, now: Long): Long? {
        if (alarm.optBoolean("ended")) return null
        val minutes = alarm.optInt("minutes")
        val only = alarm.optString("onDay").split("-").mapNotNull { it.toIntOrNull() }
        if (only.size == 3) {
            val at = Calendar.getInstance().apply {
                clear()
                set(only[0], only[1] - 1, only[2], minutes / 60, minutes % 60, 0)
            }.timeInMillis
            return if (at > now) at else null
        }
        val chosen = alarm.optInt("weekdays", 127).let { if (it and 127 == 0) 127 else it }
        val skips = alarm.optJSONArray("skipDays")
        val rest = HashSet<String>()
        if (skips != null) for (i in 0 until skips.length()) rest.add(skips.optString(i))
        val day = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        repeat(400) {
            // Monday is bit 0, Sunday bit 6.
            val bit = (day.get(Calendar.DAY_OF_WEEK) + 5) % 7
            val key = String.format(
                Locale.US,
                "%04d-%02d-%02d",
                day.get(Calendar.YEAR),
                day.get(Calendar.MONTH) + 1,
                day.get(Calendar.DAY_OF_MONTH),
            )
            if (day.timeInMillis > now && chosen and (1 shl bit) != 0 && key !in rest) {
                return day.timeInMillis
            }
            day.add(Calendar.DAY_OF_MONTH, 1)
        }
        return null
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            "android.intent.action.QUICKBOOT_POWERON",
            -> {
                AlarmScheduler.rescheduleAll(context)
                BlockerWatchService.sync(context)
                return
            }
        }
        val taskId = intent.getIntExtra(AlarmScheduler.EXTRA_TASK, -1)
        if (taskId < 0) return
        if (intent.action == AlarmScheduler.ACTION_AWAKE) {
            AlarmScheduler.cancelCheck(context, taskId)
            return
        }
        val alarm = AlarmStore.find(context, taskId) ?: return
        when (intent.getIntExtra(AlarmScheduler.EXTRA_KIND, AlarmScheduler.KIND_RING)) {
            AlarmScheduler.KIND_ASK -> ask(context, taskId, alarm)
            AlarmScheduler.KIND_RING_AGAIN -> {
                ring(context, taskId, alarm, isAgain = true)
                // The question has had its answer; nothing more is kept for it.
                if (alarm.optBoolean("ended")) {
                    AlarmStore.remove(context, taskId)
                } else {
                    AlarmStore.save(context, taskId, alarm.put("checking", false))
                }
            }
            else -> {
                ring(context, taskId, alarm, isAgain = false)
                AlarmScheduler.scheduleNext(context, taskId)
            }
        }
    }

    private fun ring(context: Context, taskId: Int, alarm: JSONObject, isAgain: Boolean) {
        val service = Intent(context, AlarmRingService::class.java)
            .putExtra(AlarmScheduler.EXTRA_TASK, taskId)
            .putExtra(AlarmRingService.EXTRA_AGAIN, isAgain)
            .putExtra(AlarmRingService.EXTRA_TITLE, alarm.optString("title"))
            .putExtra(AlarmRingService.EXTRA_BODY, alarm.optString("body"))
            .putExtra(AlarmRingService.EXTRA_CHANNEL, alarm.optString("channelName", "Alarms"))
        if (Build.VERSION.SDK_INT >= 26) {
            context.startForegroundService(service)
        } else {
            context.startService(service)
        }
    }

    /** "Are you up?" with one button; silence rings the alarm once more. */
    private fun ask(context: Context, taskId: Int, alarm: JSONObject) {
        val manager = context.getSystemService(NotificationManager::class.java)
        val channel = "alarm_ask"
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(
                    channel,
                    alarm.optString("channelName", "Alarms"),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
            Notification.Builder(context, channel)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val awake = PendingIntent.getBroadcast(
            context,
            taskId * 10 + 9,
            Intent(context, AlarmReceiver::class.java)
                .setAction(AlarmScheduler.ACTION_AWAKE)
                .putExtra(AlarmScheduler.EXTRA_TASK, taskId),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        builder
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(alarm.optString("askTitle"))
            .setContentText(alarm.optString("askBody"))
            .setAutoCancel(true)
            .setContentIntent(awake)
            .addAction(
                Notification.Action.Builder(null, alarm.optString("askAction"), awake).build(),
            )
        try {
            manager.notify(AlarmScheduler.askId(taskId), builder.build())
        } catch (_: SecurityException) {
            // Notifications are off; the alarm still rings once more.
        }
        AlarmScheduler.setExact(
            context,
            System.currentTimeMillis() + alarm.optInt("ringAfterSeconds", 120) * 1000L,
            AlarmScheduler.pending(context, taskId, AlarmScheduler.KIND_RING_AGAIN),
        )
    }
}

/**
 * Rings and shakes until the app says the puzzles are solved. A service of
 * its own, so swiping a notification away or closing the app does not make
 * it quiet.
 */
class AlarmRingService : Service() {
    private var player: MediaPlayer? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private val handler = Handler(Looper.getMainLooper())

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val taskId = intent?.getIntExtra(AlarmScheduler.EXTRA_TASK, -1) ?: -1
        val notification = notice(
            taskId,
            intent?.getStringExtra(EXTRA_TITLE).orEmpty(),
            intent?.getStringExtra(EXTRA_BODY).orEmpty(),
            intent?.getStringExtra(EXTRA_CHANNEL) ?: "Alarms",
        )
        try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(NOTICE, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED)
            } else {
                startForeground(NOTICE, notification)
            }
        } catch (_: Exception) {
            // Still rings for as long as the system lets the service live.
        }
        if (taskId < 0) {
            stopSelf()
            return START_NOT_STICKY
        }
        ringing = taskId
        isAgain = intent?.getBooleanExtra(EXTRA_AGAIN, false) ?: false
        startSound()
        onRinging?.invoke(taskId)
        // Nobody there: stop after a while instead of ringing all day.
        handler.removeCallbacksAndMessages(null)
        handler.postDelayed({ stopSelf() }, MAX_RING_MILLIS)
        return START_NOT_STICKY
    }

    private fun startSound() {
        if (player != null) return
        val power = getSystemService(POWER_SERVICE) as PowerManager
        wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "companion:alarm").apply {
            acquire(MAX_RING_MILLIS)
        }
        try {
            val sound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                setDataSource(this@AlarmRingService, sound)
                isLooping = true
                prepare()
                start()
            }
        } catch (_: Exception) {
            // No sound to play; the shaking and the screen still wake.
            player = null
        }
        try {
            @Suppress("DEPRECATION")
            val vibrator = getSystemService(VIBRATOR_SERVICE) as Vibrator
            val pattern = longArrayOf(0, 600, 600)
            if (Build.VERSION.SDK_INT >= 26) {
                vibrator.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(pattern, 0)
            }
        } catch (_: Exception) {
        }
    }

    private fun notice(taskId: Int, title: String, body: String, channelName: String): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        val open = PendingIntent.getActivity(
            this,
            2,
            Intent(this, MainActivity::class.java)
                .putExtra(AlarmScheduler.EXTRA_TASK, taskId)
                .addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                ),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, channelName, NotificationManager.IMPORTANCE_HIGH).apply {
                    // The service plays the sound itself.
                    setSound(null, null)
                    enableVibration(false)
                    lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                },
            )
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(title)
            .setContentText(body)
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setContentIntent(open)
            .setFullScreenIntent(open, true)
            .build()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        try {
            player?.stop()
            player?.release()
        } catch (_: Exception) {
        }
        player = null
        try {
            @Suppress("DEPRECATION")
            (getSystemService(VIBRATOR_SERVICE) as Vibrator).cancel()
        } catch (_: Exception) {
        }
        try {
            wakeLock?.takeIf { it.isHeld }?.release()
        } catch (_: Exception) {
        }
        ringing = null
        super.onDestroy()
    }

    companion object {
        const val EXTRA_AGAIN = "alarm_again"
        const val EXTRA_TITLE = "alarm_title"
        const val EXTRA_BODY = "alarm_body"
        const val EXTRA_CHANNEL = "alarm_channel"
        private const val CHANNEL = "alarm_ring"
        private const val NOTICE = 4301
        private const val MAX_RING_MILLIS = 10 * 60_000L

        /** The task whose alarm is ringing now. */
        @Volatile
        var ringing: Int? = null

        /** Whether it rings because nobody said they were up. */
        @Volatile
        var isAgain = false

        /** Told when an alarm starts, so an open app can show it at once. */
        var onRinging: ((Int) -> Unit)? = null

        fun stop(context: Context) {
            context.stopService(Intent(context, AlarmRingService::class.java))
        }
    }
}
