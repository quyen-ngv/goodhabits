package com.luxofons.socius

import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.view.View
import android.view.WindowManager

/**
 * Notices when one of the apps the user chose comes to the foreground and
 * brings the companion in front of it.
 *
 * It asks the system which app was opened last (usage access) and never
 * looks at what is on the screen. It does not use an accessibility service:
 * banking apps treat any app holding that permission as a risk.
 */
class BlockerWatchService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private lateinit var usage: UsageStatsManager
    private var foregroundPackage: String? = null
    private var readFrom = 0L
    private var lastInterceptPackage: String? = null
    private var lastInterceptAt = 0L
    private var cover: View? = null

    private val tick = object : Runnable {
        override fun run() {
            look()
            handler.postDelayed(this, TICK_MILLIS)
        }
    }

    /** Nothing can be opened while the screen is off, so nothing is asked. */
    private val screen = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            handler.removeCallbacks(tick)
            if (intent.action == Intent.ACTION_SCREEN_ON) startLooking()
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        usage = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(
                NOTIFICATION_ID,
                notification(),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification())
        }
        val filter = IntentFilter(Intent.ACTION_SCREEN_ON).apply {
            addAction(Intent.ACTION_SCREEN_OFF)
        }
        registerReceiver(screen, filter)
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (power.isInteractive) startLooking()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        unregisterReceiver(screen)
        removeCover()
        super.onDestroy()
    }

    private fun startLooking() {
        // What was opened while nobody asked is found again from here.
        readFrom = System.currentTimeMillis() - LOOK_BACK_MILLIS
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    private fun look() {
        val now = System.currentTimeMillis()
        val events = try {
            usage.queryEvents(readFrom, now)
        } catch (_: Exception) {
            null
        } ?: return
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
                foregroundPackage = event.packageName
            }
            if (event.timeStamp >= readFrom) readFrom = event.timeStamp + 1
        }
        foregroundPackage?.let(::evaluate)
    }

    private fun evaluate(pkg: String) {
        if (BlockerStore.isSuspended(this)) return
        if (pkg !in BlockerStore.blocked(this)) return
        val now = System.currentTimeMillis()
        if (BlockerStore.isPaused(this, now)) return
        if (!BlockerStore.hasPass(this, pkg, now)) intercept(pkg, now)
    }

    private fun intercept(pkg: String, now: Long) {
        // The app stays the last one opened until the companion is in front.
        if (pkg == lastInterceptPackage && now - lastInterceptAt < DEBOUNCE_MILLIS) return
        lastInterceptPackage = pkg
        lastInterceptAt = now

        showCover()
        val intent = Intent(this, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_INTERCEPT_PACKAGE, pkg)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
        try {
            startActivity(intent)
        } catch (_: Exception) {
            removeCover()
        }
    }

    /**
     * A plain sheet over the app for the moment the companion needs to come
     * to the front. It hides the feed at once, and a visible window is what
     * lets a service open a screen.
     */
    private fun showCover() {
        if (cover != null || !Settings.canDrawOverlays(this)) return
        val night = resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
        val view = View(this).apply {
            setBackgroundColor(if (night) COVER_DARK else COVER_LIGHT)
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.OPAQUE,
        )
        try {
            (getSystemService(Context.WINDOW_SERVICE) as WindowManager).addView(view, params)
            cover = view
            handler.postDelayed(::removeCover, COVER_MILLIS)
        } catch (_: Exception) {
            cover = null
        }
    }

    private fun removeCover() {
        val view = cover ?: return
        cover = null
        try {
            (getSystemService(Context.WINDOW_SERVICE) as WindowManager).removeView(view)
        } catch (_: Exception) {
        }
    }

    private fun notification(): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                getString(R.string.watch_channel_name),
                NotificationManager.IMPORTANCE_MIN,
            ).apply { setShowBadge(false) },
        )
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return Notification.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(getString(R.string.watch_notification_title))
            .setContentText(getString(R.string.watch_notification_text))
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }

    companion object {
        private const val CHANNEL = "watch"
        private const val NOTIFICATION_ID = 7301
        private const val TICK_MILLIS = 500L
        private const val LOOK_BACK_MILLIS = 10_000L
        private const val DEBOUNCE_MILLIS = 1_500L
        private const val COVER_MILLIS = 1_200L
        private const val COVER_LIGHT = 0xFFFFFBEB.toInt()
        private const val COVER_DARK = 0xFF0F172A.toInt()

        /** Whether the system tells this app which app was opened last. */
        fun hasUsageAccess(context: Context): Boolean {
            val ops = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val mode = if (Build.VERSION.SDK_INT >= 29) {
                ops.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            } else {
                @Suppress("DEPRECATION")
                ops.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            }
            return mode == AppOpsManager.MODE_ALLOWED
        }

        /** Both permissions the companion needs to step in front of an app. */
        fun isAllowed(context: Context): Boolean =
            hasUsageAccess(context) && Settings.canDrawOverlays(context)

        /** Opens the settings page of the first permission still missing. */
        fun openSettings(context: Context) {
            val pkg = Uri.parse("package:${context.packageName}")
            val wanted = if (!hasUsageAccess(context)) {
                Settings.ACTION_USAGE_ACCESS_SETTINGS
            } else {
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION
            }
            try {
                context.startActivity(
                    Intent(wanted, pkg).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
            } catch (_: Exception) {
                // Some phones only have the list of every app.
                context.startActivity(Intent(wanted).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
        }

        /** Runs the watch while there is something to watch, and not otherwise. */
        fun sync(context: Context) {
            val intent = Intent(context, BlockerWatchService::class.java)
            val wanted = isAllowed(context) && !BlockerStore.isSuspended(context) &&
                BlockerStore.blocked(context).isNotEmpty()
            try {
                if (wanted) context.startForegroundService(intent) else context.stopService(intent)
            } catch (_: Exception) {
                // Started from somewhere the system does not allow; the next
                // time the app is opened it starts again.
            }
        }
    }
}
