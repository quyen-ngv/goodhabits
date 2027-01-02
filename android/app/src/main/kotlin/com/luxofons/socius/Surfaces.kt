package com.luxofons.socius

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * What the home-screen widget shows. The app hands it over whenever today's
 * list changes; the widget is drawn while the app is not running, so it
 * also holds what to show once that day is over.
 */
object WidgetStore {
    private const val FILE = "today_widget"
    const val IMAGE = "widget_companion.png"
    const val IMAGE_NEXT = "widget_companion_next.png"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun save(context: Context, args: Map<String, Any?>) {
        prefs(context).edit()
            .putString("day", args["day"] as? String)
            .putString("title", args["title"] as? String)
            .putString("titleNext", args["titleNext"] as? String)
            .putString("footer", args["footer"] as? String)
            .putString("emptyText", args["emptyText"] as? String)
            .remove("open")
            .putString("items", JSONArray(args["items"] as? List<*> ?: emptyList<String>()).toString())
            .putString("habits", JSONArray(args["habits"] as? List<*> ?: emptyList<String>()).toString())
            .putString("itemIds", JSONArray(args["itemIds"] as? List<*> ?: emptyList<Int>()).toString())
            .putString("titles", JSONArray(args["titles"] as? List<*> ?: emptyList<String>()).toString())
            .putString("spendToday", args["spendToday"] as? String)
            .putString("spendMonth", args["spendMonth"] as? String)
            .putString("labels", JSONObject(args["labels"] as? Map<*, *> ?: emptyMap<String, String>()).toString())
            .putString("guard", JSONObject(args["guard"] as? Map<*, *> ?: emptyMap<String, Int>()).toString())
            .apply()
        (args["scenes"] as? Map<*, *>)?.forEach { (phase, bytes) ->
            if (phase is String && bytes is ByteArray) {
                File(context.filesDir, "widget_scene_$phase.png").writeBytes(bytes)
            }
        }
        (args["image"] as? ByteArray)?.let { File(context.filesDir, IMAGE).writeBytes(it) }
        (args["imageNext"] as? ByteArray)?.let { File(context.filesDir, IMAGE_NEXT).writeBytes(it) }
    }

    class State(
        val title: String?,
        val lines: List<String>,
        val footer: String?,
        val emptyText: String?,
        val image: String,
        /** The task behind each line; empty once the day is over. */
        val ids: List<Int>,
    )

    /** The scenery for this hour of the day, if the app has drawn it. */
    fun scene(context: Context): File? {
        val phase = when (java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY)) {
            in 5..10 -> "morning"
            in 11..16 -> "day"
            in 17..20 -> "evening"
            else -> "night"
        }
        return File(context.filesDir, "widget_scene_$phase.png").takeIf { it.exists() }
    }

    fun spendToday(context: Context): String {
        val prefs = prefs(context)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        // Yesterday's figure is not today's.
        return if (prefs.getString("day", null) == today) {
            prefs.getString("spendToday", null).orEmpty()
        } else {
            ""
        }
    }

    /**
     * One of today's numbers about the paused apps ("walks", "opens",
     * "waitedSeconds", "savedMinutes", "openItems"). They belong to the day
     * the app wrote them on: a new day starts from nothing.
     */
    fun guard(context: Context, key: String): Int {
        val prefs = prefs(context)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        if (prefs.getString("day", null) != today) return 0
        return try {
            JSONObject(prefs.getString("guard", null) ?: "{}").optInt(key)
        } catch (_: Exception) {
            0
        }
    }

    /** A word on a widget in the language of the app, or null before the app said it. */
    fun label(context: Context, key: String): String? = try {
        JSONObject(prefs(context).getString("labels", null) ?: "{}").optString(key).ifEmpty { null }
    } catch (_: Exception) {
        null
    }

    /**
     * Ticks [taskId] off: it leaves the widget at once and waits here until
     * the app is opened, which does the real ticking.
     */
    @Synchronized
    fun tick(context: Context, taskId: Int) {
        val prefs = prefs(context)
        val ids = ints(prefs.getString("itemIds", null))
        val index = ids.indexOf(taskId)
        if (index < 0) return
        val items = strings(prefs.getString("items", null)).toMutableList()
        if (index < items.size) items.removeAt(index)
        val titles = strings(prefs.getString("titles", null))
        val open = (prefs.getInt("open", -1).takeIf { it >= 0 } ?: titles.lastIndex) - 1
        val ticks = ints(prefs.getString("ticks", null)) + taskId
        val edit = prefs.edit()
            .putString("itemIds", JSONArray(ids - taskId).toString())
            .putString("items", JSONArray(items).toString())
            .putString("ticks", JSONArray(ticks).toString())
        if (open >= 0 && open < titles.size) {
            edit.putInt("open", open).putString("title", titles[open])
        }
        edit.apply()
    }

    /** The tasks ticked on the widget since the app last asked. */
    @Synchronized
    fun takeTicks(context: Context): List<Int> {
        val prefs = prefs(context)
        val ticks = ints(prefs.getString("ticks", null))
        prefs.edit().remove("ticks").apply()
        return ticks
    }

    private fun ints(json: String?): List<Int> {
        val array = try {
            JSONArray(json ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        return List(array.length()) { array.optInt(it) }
    }

    fun read(context: Context): State {
        val prefs = prefs(context)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        // Once the day the list belongs to is over, the habits are all open
        // again and the plant starts from a seed.
        val isSameDay = prefs.getString("day", null) == today
        return State(
            title = prefs.getString(if (isSameDay) "title" else "titleNext", null),
            lines = strings(prefs.getString(if (isSameDay) "items" else "habits", null)),
            footer = if (isSameDay) prefs.getString("footer", null) else null,
            emptyText = prefs.getString("emptyText", null),
            image = if (isSameDay) IMAGE else IMAGE_NEXT,
            ids = if (isSameDay) ints(prefs.getString("itemIds", null)) else emptyList(),
        )
    }

    private fun strings(json: String?): List<String> {
        val array = try {
            JSONArray(json ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        return List(array.length()) { array.optString(it) }
    }
}

/**
 * Minutes the paused apps were in front today, read from the system's own
 * record, so the number is right even while this app is not running.
 */
object SocialUse {
    /** Null when the system does not let this app see which apps are used. */
    fun minutesToday(context: Context): Int? {
        val midnight = java.util.Calendar.getInstance().apply {
            set(java.util.Calendar.HOUR_OF_DAY, 0)
            set(java.util.Calendar.MINUTE, 0)
            set(java.util.Calendar.SECOND, 0)
            set(java.util.Calendar.MILLISECOND, 0)
        }.timeInMillis
        val use = between(context, midnight, System.currentTimeMillis()) ?: return null
        return (use.values.sum() / 60_000L).toInt()
    }

    /**
     * Milliseconds each paused app was in front between [from] and [to].
     * Null when the system does not let this app see which apps are used.
     */
    fun between(context: Context, from: Long, to: Long): Map<String, Long>? {
        if (!BlockerWatchService.hasUsageAccess(context)) return null
        val packages = BlockerStore.blocked(context)
        val end = minOf(to, System.currentTimeMillis())
        if (packages.isEmpty() || end <= from) return emptyMap()
        val usage = context.getSystemService(Context.USAGE_STATS_SERVICE)
            as android.app.usage.UsageStatsManager
        val events = try {
            usage.queryEvents(from, end)
        } catch (_: Exception) {
            return null
        }
        val event = android.app.usage.UsageEvents.Event()
        // By screen, not by app: moving between two screens of one app
        // pauses the first after the second is already in front.
        val since = HashMap<String, Long>()
        val seen = HashSet<String>()
        val total = HashMap<String, Long>()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName ?: continue
            if (pkg !in packages) continue
            val screen = pkg + "/" + event.className
            when (event.eventType) {
                android.app.usage.UsageEvents.Event.ACTIVITY_RESUMED -> {
                    seen.add(screen)
                    if (screen !in since) since[screen] = event.timeStamp
                }
                android.app.usage.UsageEvents.Event.ACTIVITY_PAUSED,
                android.app.usage.UsageEvents.Event.ACTIVITY_STOPPED -> {
                    // A screen that closes without having opened in this
                    // stretch was in front since before it began.
                    val start = since.remove(screen) ?: if (seen.add(screen)) from else null
                    if (start != null) total[pkg] = (total[pkg] ?: 0L) + event.timeStamp - start
                }
            }
        }
        // Still in front when the stretch ended.
        since.forEach { (screen, start) ->
            val pkg = screen.substringBefore('/')
            total[pkg] = (total[pkg] ?: 0L) + end - start
        }
        return total
    }
}

/**
 * The one widget. Its subject is social media: minutes spent there today,
 * the time walking away saved, the time waited at the pause. To-dos and
 * spending share one small line.
 */
class TodayWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { render(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        newOptions: Bundle,
    ) = render(context, manager, id)

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            manager.getAppWidgetIds(ComponentName(context, TodayWidgetProvider::class.java))
                .forEach { render(context, manager, it) }
        }

        /** "23m", "1h 5m": minutes written short, with the app's own units. */
        private fun span(context: Context, minutes: Int): String {
            val m = WidgetStore.label(context, "unitMin") ?: "m"
            val h = WidgetStore.label(context, "unitHour") ?: "h"
            if (minutes < 60) return "$minutes$m"
            val rest = minutes % 60
            return "${minutes / 60}$h" + if (rest > 0) " $rest$m" else ""
        }

        private fun render(context: Context, manager: AppWidgetManager, id: Int) {
            val options = manager.getAppWidgetOptions(id)
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 110)
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, width)
            // A big square one has room for the companion on top as well.
            val isWide = width >= 250 && width > height * 1.2
            val views = RemoteViews(
                context.packageName,
                if (isWide) R.layout.widget_guard_wide else R.layout.widget_guard,
            )
            for ((view, key) in listOf(
                R.id.guard_label to "spent",
                R.id.guard_saved_label to "saved",
                R.id.guard_waited_label to "waited",
            )) {
                WidgetStore.label(context, key)?.let { views.setTextViewText(view, it) }
            }
            views.setTextViewText(
                R.id.guard_minutes,
                SocialUse.minutesToday(context)?.let { span(context, it) } ?: "–",
            )
            // An estimate, and marked as one.
            val saved = WidgetStore.guard(context, "savedMinutes")
            views.setTextViewText(R.id.guard_saved, if (saved > 0) "≈" + span(context, saved) else span(context, 0))
            // Any wait at all shows as a minute at least.
            val waited = (WidgetStore.guard(context, "waitedSeconds") + 59) / 60
            views.setTextViewText(R.id.guard_waited, span(context, waited))

            val open = WidgetStore.guard(context, "openItems")
            val spent = WidgetStore.spendToday(context)
            val minor = listOfNotNull(
                if (open > 0) "○ $open" else "✓",
                spent.ifEmpty { null },
            ).joinToString("   ·   ")
            views.setTextViewText(R.id.guard_minor, minor)

            // On a low one the companion and the time spent come first.
            fun show(view: Int, isShown: Boolean) =
                views.setViewVisibility(view, if (isShown) View.VISIBLE else View.GONE)
            show(R.id.guard_row, height >= 140)
            show(R.id.guard_minor, height >= 170)
            if (isWide) show(R.id.guard_row_more, height >= 190)

            // The companion in its scenery, as on the home screen of the app.
            val picture = File(context.filesDir, WidgetStore.read(context).image)
            if (picture.exists()) {
                BitmapFactory.decodeFile(picture.path)?.let {
                    views.setImageViewBitmap(R.id.widget_companion, it)
                }
            }
            WidgetStore.scene(context)?.let { file ->
                BitmapFactory.decodeFile(file.path)?.let {
                    views.setImageViewBitmap(R.id.widget_scene, fitted(it, width, height))
                }
            }
            if (isWide) {
                WidgetStore.label(context, "walks")?.let { views.setTextViewText(R.id.guard_walks_label, it) }
                WidgetStore.label(context, "opens")?.let { views.setTextViewText(R.id.guard_opens_label, it) }
                views.setTextViewText(R.id.guard_walks, WidgetStore.guard(context, "walks").toString())
                views.setTextViewText(R.id.guard_opens, WidgetStore.guard(context, "opens").toString())
            }
            views.setOnClickPendingIntent(R.id.widget_root, openApp(context))
            manager.updateAppWidget(id, views)
        }
    }
}

/**
 * A quiet countdown in the status bar while an app is open "for a few
 * minutes", so the user sees how long is left before the companion steps
 * in again. It makes no sound and goes away by itself.
 */
object PassNotice {
    private const val CHANNEL = "pass"
    private const val ID = 4201

    fun show(context: Context, title: String, body: String, endsAt: Long, channelName: String) {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val remaining = endsAt - System.currentTimeMillis()
        if (remaining <= 0) return
        val manager = context.getSystemService(NotificationManager::class.java)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, channelName, NotificationManager.IMPORTANCE_LOW),
            )
            Notification.Builder(context, CHANNEL).setTimeoutAfter(remaining)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(title)
            .setContentText(body)
            .setWhen(endsAt)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openApp(context))
        manager.notify(ID, builder.build())
    }

    fun cancel(context: Context) =
        context.getSystemService(NotificationManager::class.java).cancel(ID)
}

/**
 * A quiet notification that stays in the shade with one button: type
 * "45k coffee" or "todo call mum tomorrow 9am" and send, without opening the
 * app. The line is kept here until [QuickEntrySaver] has it read into the
 * list or the spending, and a second notification says how that went.
 * Nothing but the permission to show notifications is needed.
 */
object QuickEntryNotice {
    private const val FILE = "quick_entry"
    private const val CHANNEL = "quick_entry"
    private const val ID = 4202
    private const val RESULT_CHANNEL = "quick_result"
    private const val RESULT_ID = 4203

    /** Good news goes away by itself; what went wrong stays. */
    private const val RESULT_MS = 15_000L
    private const val PENDING = "pending"
    const val ACTION = "com.luxofons.socius.QUICK_ENTRY"
    const val KEY_TEXT = "text"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    private val TEXTS = listOf(
        "title", "body", "action", "hint", "guide", "notYetTitle", "notYetBody",
        "channelName", "resultChannelName",
    )

    fun isEnabled(context: Context) = prefs(context).getBoolean("enabled", false)

    /** Turns it on with the texts in the language the app is using. */
    fun enable(context: Context, args: Map<String, Any?>) {
        val edit = prefs(context).edit().putBoolean("enabled", true)
        for (key in TEXTS) {
            edit.putString(key, args[key] as? String ?: "")
        }
        edit.apply()
        show(context, null)
    }

    fun disable(context: Context) {
        prefs(context).edit().putBoolean("enabled", false).apply()
        context.getSystemService(NotificationManager::class.java).cancel(ID)
    }

    private fun mayNotify(context: Context) = Build.VERSION.SDK_INT < 33 ||
        context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED

    /** Says what became of a line, where it is seen and felt at once. */
    fun showResult(context: Context, title: String, body: String, isAdded: Boolean) {
        // The pinned one says it too, which also ends its "sending" spinner.
        if (isEnabled(context)) {
            show(context, if (body.isEmpty()) title else "$title: $body")
        }
        if (!mayNotify(context)) return
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                RESULT_CHANNEL,
                prefs(context).getString("resultChannelName", null).orEmpty().ifEmpty { "Socius" },
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                setSound(null, null)
                enableVibration(true)
            },
        )
        val builder = Notification.Builder(context, RESULT_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(openApp(context))
        if (isAdded) builder.setTimeoutAfter(RESULT_MS)
        manager.notify(RESULT_ID, builder.build())
    }

    /** The line is safe here, but only opening the app will save it. */
    fun showNotYet(context: Context) {
        val texts = prefs(context)
        showResult(
            context,
            texts.getString("notYetTitle", null).orEmpty(),
            texts.getString("notYetBody", null).orEmpty(),
            isAdded = false,
        )
    }

    /** Shows it; [result] is what became of the line just sent. */
    fun show(context: Context, result: String?) {
        if (!mayNotify(context)) return
        val texts = prefs(context)
        val manager = context.getSystemService(NotificationManager::class.java)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL,
                    texts.getString("channelName", null).orEmpty().ifEmpty { "Socius" },
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        // The system writes the typed line into this intent, so it has to
        // be one it may change.
        val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        val send = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, QuickEntryReceiver::class.java).setAction(ACTION),
            mutable or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val input = RemoteInput.Builder(KEY_TEXT)
            .setLabel(texts.getString("hint", null).orEmpty())
            .build()
        val action = Notification.Action.Builder(
            Icon.createWithResource(context, R.drawable.ic_stat_companion),
            texts.getString("action", null).orEmpty(),
            send,
        ).addRemoteInput(input).build()
        val body = result ?: texts.getString("body", null).orEmpty()
        // Pulled open, it shows how to write each kind of line.
        val guide = listOfNotNull(result, texts.getString("guide", null))
            .filter { it.isNotEmpty() }.joinToString("\n").ifEmpty { body }
        builder
            .setSmallIcon(R.drawable.ic_stat_companion)
            .setContentTitle(texts.getString("title", null).orEmpty())
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(guide))
            .setShowWhen(false)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .addAction(action)
            .setContentIntent(openApp(context))
        manager.notify(ID, builder.build())
    }

    @Synchronized
    fun add(context: Context, text: String) {
        val lines = JSONArray(prefs(context).getString(PENDING, null) ?: "[]")
        lines.put(JSONObject().put("text", text).put("at", System.currentTimeMillis()))
        prefs(context).edit().putString(PENDING, lines.toString()).apply()
    }

    @Synchronized
    fun hasLines(context: Context) = prefs(context).contains(PENDING)

    /** The lines sent since the app last asked, oldest first. */
    @Synchronized
    fun take(context: Context): List<Map<String, Any>> {
        val lines = JSONArray(prefs(context).getString(PENDING, null) ?: "[]")
        prefs(context).edit().remove(PENDING).apply()
        if (lines.length() > 0) {
            // What was said about an earlier line is no longer the latest.
            context.getSystemService(NotificationManager::class.java).cancel(RESULT_ID)
        }
        return (0 until lines.length()).map {
            val line = lines.getJSONObject(it)
            mapOf("text" to line.getString("text"), "at" to line.getLong("at"))
        }
    }
}

/** Takes the line typed into the notification, and puts it back after a restart. */
class QuickEntryReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != QuickEntryNotice.ACTION) {
            if (QuickEntryNotice.isEnabled(context)) QuickEntryNotice.show(context, null)
            return
        }
        val text = RemoteInput.getResultsFromIntent(intent)
            ?.getCharSequence(QuickEntryNotice.KEY_TEXT)?.toString()?.trim()
        if (text.isNullOrEmpty()) {
            // Showing it again is what ends the "sending" spinner.
            QuickEntryNotice.show(context, null)
            return
        }
        QuickEntryNotice.add(context, text)
        QuickEntrySaver.save(context.applicationContext, goAsync())
    }
}

/**
 * Has a typed line saved at once, so the user can be told whether it worked.
 * Reading a line is the app's own (Dart) code: a running app is asked to do
 * it, and otherwise that code is started without a screen for a moment.
 * Everything here runs on the main thread.
 */
object QuickEntrySaver {
    private const val TAG = "QuickEntrySaver"
    private const val ENTRY_POINT = "quickEntryMain"

    /** The system allows a broadcast about ten seconds. */
    private const val WAIT_MS = 9_000L
    private const val ENGINE_MS = 30_000L

    private val main = Handler(Looper.getMainLooper())
    private val waiting = mutableListOf<BroadcastReceiver.PendingResult>()
    private var engine: FlutterEngine? = null

    fun save(context: Context, broadcast: BroadcastReceiver.PendingResult) {
        waiting += broadcast
        main.postDelayed({
            if (broadcast in waiting) {
                // Too slow. A line already taken is still being saved and
                // will be reported; one that was not waits for the app.
                if (QuickEntryNotice.hasLines(context)) {
                    QuickEntryNotice.showNotYet(context)
                } else {
                    QuickEntryNotice.show(context, null)
                }
                waiting -= broadcast
                broadcast.finish()
            }
        }, WAIT_MS)
        val app = MainActivity.runningSurfaces
        if (app != null) {
            app.invokeMethod("onQuickEntry", null)
        } else if (engine == null) {
            try {
                start(context)
            } catch (e: Exception) {
                Log.w(TAG, "Could not start without a screen", e)
                finish(context)
            }
        }
    }

    private fun start(context: Context) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context)
        loader.ensureInitializationComplete(context, null)
        val started = FlutterEngine(context)
        engine = started
        MethodChannel(started.dartExecutor.binaryMessenger, MainActivity.SURFACES)
            .setMethodCallHandler { call, result -> onCall(context, call, result) }
        started.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRY_POINT),
        )
        main.postDelayed({
            if (engine === started) {
                engine = null
                started.destroy()
            }
        }, ENGINE_MS)
    }

    /** What the app's code asks for while it saves the lines. */
    fun onCall(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeQuickEntries" -> result.success(QuickEntryNotice.take(context))
            "showQuickResult" -> {
                QuickEntryNotice.showResult(
                    context,
                    title = call.argument<String>("title").orEmpty(),
                    body = call.argument<String>("body").orEmpty(),
                    isAdded = call.argument<Boolean>("isAdded") ?: false,
                )
                result.success(null)
            }
            "finishQuickEntry" -> {
                result.success(null)
                // Not inside the call: ending the engine ends the call too.
                main.post { finish(context.applicationContext) }
            }
            else -> result.notImplemented()
        }
    }

    private fun finish(context: Context) {
        // Sent in the moment between the last look and now.
        if (QuickEntryNotice.hasLines(context)) QuickEntryNotice.showNotYet(context)
        waiting.forEach { it.finish() }
        waiting.clear()
        engine?.destroy()
        engine = null
    }
}

/**
 * The middle of [source] in the shape of a widget [widthDp] by [heightDp],
 * with the widget's round corners: the scenery is drawn wide, and a square
 * widget shows its middle instead of a squeezed picture.
 */
private fun fitted(source: android.graphics.Bitmap, widthDp: Int, heightDp: Int): android.graphics.Bitmap {
    val shape = widthDp.coerceAtLeast(1).toFloat() / heightDp.coerceAtLeast(1)
    var width = source.width
    var height = source.height
    if (width.toFloat() / height > shape) {
        width = (height * shape).toInt().coerceAtLeast(1)
    } else {
        height = (width / shape).toInt().coerceAtLeast(1)
    }
    val result = android.graphics.Bitmap.createBitmap(width, height, android.graphics.Bitmap.Config.ARGB_8888)
    val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
    val shader = android.graphics.BitmapShader(
        source,
        android.graphics.Shader.TileMode.CLAMP,
        android.graphics.Shader.TileMode.CLAMP,
    )
    // The ground and the horizon are low in the picture: keep the bottom.
    shader.setLocalMatrix(
        android.graphics.Matrix().apply {
            setTranslate(-(source.width - width) / 2f, -(source.height - height).toFloat())
        },
    )
    paint.shader = shader
    val radius = width * 24f / widthDp.coerceAtLeast(1)
    android.graphics.Canvas(result).drawRoundRect(
        android.graphics.RectF(0f, 0f, width.toFloat(), height.toFloat()),
        radius,
        radius,
        paint,
    )
    return result
}

/** Ticks an item off from the widget. */
class WidgetTickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val taskId = intent.getIntExtra(EXTRA_TASK, -1)
        if (taskId < 0) return
        WidgetStore.tick(context, taskId)
        TodayWidgetProvider.refreshAll(context)
    }

    companion object {
        private const val EXTRA_TASK = "task"

        fun intent(context: Context, taskId: Int): PendingIntent = PendingIntent.getBroadcast(
            context,
            taskId,
            Intent(context, WidgetTickReceiver::class.java).putExtra(EXTRA_TASK, taskId),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}

/** A tile in Quick Settings: one tap opens the app with the keyboard up. */
class QuickNoteTileService : android.service.quicksettings.TileService() {
    override fun onClick() {
        val intent = Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            .putExtra(MainActivity.EXTRA_ACTION, "note")
        if (Build.VERSION.SDK_INT >= 34) {
            startActivityAndCollapse(openApp(this, "note"))
        } else {
            @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
            startActivityAndCollapse(intent)
        }
    }
}

/**
 * Opens the app; with [action] it opens straight at that ("expense",
 * "todo", "voice" or "note").
 */
private fun openApp(context: Context, action: String? = null): PendingIntent = PendingIntent.getActivity(
    context,
    // One pending intent for each action, or they would overwrite each other.
    action?.hashCode() ?: 0,
    Intent(context, MainActivity::class.java)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        .apply { if (action != null) putExtra(MainActivity.EXTRA_ACTION, action) },
    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
)
