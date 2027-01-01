package com.luxofons.socius

import android.content.Context
import android.content.SharedPreferences
import java.util.Calendar

/**
 * What the blocker needs to remember between the app and the service
 * that watches: which apps to intercept and which have a temporary pass.
 * Stored on the device only.
 */
object BlockerStore {
    private const val FILE = "blocker"
    private const val KEY_BLOCKED = "blocked"
    private const val KEY_PASS_PREFIX = "pass_until_"
    private const val KEY_FOCUS = "focus_until"
    private const val KEY_SUSPENDED = "suspended"
    private const val KEY_GRANTED_PREFIX = "granted_at_"
    private const val KEY_WINDOWS = "windows"
    private const val KEY_PAUSED = "paused_until"
    private const val KEY_MUTING = "muting"

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun blocked(context: Context): Set<String> =
        prefs(context).getStringSet(KEY_BLOCKED, emptySet()) ?: emptySet()

    fun setBlocked(context: Context, packages: Collection<String>) {
        prefs(context).edit().putStringSet(KEY_BLOCKED, packages.toSet()).apply()
    }

    /**
     * Whether stepping in is switched off as a whole, with the choice of
     * apps kept: the free days are over and no plan was chosen.
     */
    fun isSuspended(context: Context): Boolean =
        prefs(context).getBoolean(KEY_SUSPENDED, false)

    fun setSuspended(context: Context, suspended: Boolean) {
        prefs(context).edit().putBoolean(KEY_SUSPENDED, suspended).apply()
    }

    /**
     * Whether the user switched blocking off for a while. It ends by itself,
     * and a focus session started meanwhile still keeps the apps shut. The
     * apps stay chosen, so the time spent in them goes on being counted.
     */
    fun isPaused(context: Context, now: Long): Boolean =
        now < prefs(context).getLong(KEY_PAUSED, 0L) && now >= focusUntil(context)

    /** [until] is in epoch millis; 0 switches blocking back on. */
    fun setPausedUntil(context: Context, until: Long) {
        prefs(context).edit().putLong(KEY_PAUSED, until).apply()
    }

    /** Epoch millis until which [pkg] may be used without interception. */
    fun passUntil(context: Context, pkg: String): Long =
        prefs(context).getLong(KEY_PASS_PREFIX + pkg, 0L)

    /**
     * Epoch millis until which a focus session runs. Until then the chosen
     * apps are stopped whatever pass they hold.
     */
    fun focusUntil(context: Context): Long = prefs(context).getLong(KEY_FOCUS, 0L)

    fun setFocusUntil(context: Context, until: Long) {
        prefs(context).edit().putLong(KEY_FOCUS, until).apply()
    }

    fun grantPass(context: Context, pkg: String, minutes: Int) {
        val now = System.currentTimeMillis()
        prefs(context).edit()
            .putLong(KEY_PASS_PREFIX + pkg, now + minutes * 60_000L)
            .putLong(KEY_GRANTED_PREFIX + pkg, now)
            .apply()
    }

    /** Quiet hours: minutes after midnight, and bit 0 of [weekdays] is Monday. */
    private class Window(val start: Int, val end: Int, val weekdays: Int)

    /** Each window is a map with "start", "end" and "weekdays". */
    fun setWindows(context: Context, windows: List<Map<String, Any?>>) {
        val text = windows.joinToString(";") { window ->
            listOf("start", "end", "weekdays")
                .joinToString(",") { ((window[it] as? Number)?.toInt() ?: 0).toString() }
        }
        prefs(context).edit().putString(KEY_WINDOWS, text).apply()
    }

    private fun windows(context: Context): List<Window> =
        prefs(context).getString(KEY_WINDOWS, null).orEmpty().split(";").mapNotNull { part ->
            val numbers = part.split(",").mapNotNull(String::toIntOrNull)
            if (numbers.size == 3) Window(numbers[0], numbers[1], numbers[2]) else null
        }

    /**
     * Whether the pass of [pkg] still opens it: not one from before a focus
     * session or quiet hours began.
     */
    fun hasPass(context: Context, pkg: String, now: Long): Boolean {
        if (passUntil(context, pkg) <= now || now < focusUntil(context)) return false
        val began = windowBegan(context, now) ?: return true
        return prefs(context).getLong(KEY_GRANTED_PREFIX + pkg, 0L) >= began
    }

    /** Whether [pkg] is kept shut at [now]: chosen, and nothing lets it open. */
    fun isShut(context: Context, pkg: String, now: Long): Boolean =
        !isSuspended(context) && pkg in blocked(context) &&
            !isPaused(context, now) && !hasPass(context, pkg, now)

    /** Whether the notifications of the apps kept shut are taken away. */
    fun isMuting(context: Context): Boolean = prefs(context).getBoolean(KEY_MUTING, false)

    fun setMuting(context: Context, muting: Boolean) {
        prefs(context).edit().putBoolean(KEY_MUTING, muting).apply()
    }

    /** When the newest of the quiet hours running at [now] began, or null. */
    private fun windowBegan(context: Context, now: Long): Long? {
        var newest: Long? = null
        for (window in windows(context)) {
            // One that began yesterday may still be running.
            for (back in 0..1) {
                val day = Calendar.getInstance().apply {
                    timeInMillis = now
                    add(Calendar.DAY_OF_MONTH, -back)
                }
                val bit = (day.get(Calendar.DAY_OF_WEEK) + 5) % 7
                if (window.weekdays and (1 shl bit) == 0) continue
                val start = at(day, window.start)
                if (window.end <= window.start) day.add(Calendar.DAY_OF_MONTH, 1)
                val end = at(day, window.end)
                if (now in start until end && start > (newest ?: 0L)) newest = start
            }
        }
        return newest
    }

    private fun at(day: Calendar, minutes: Int): Long = (day.clone() as Calendar).apply {
        set(Calendar.HOUR_OF_DAY, minutes / 60)
        set(Calendar.MINUTE, minutes % 60)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }.timeInMillis
}
