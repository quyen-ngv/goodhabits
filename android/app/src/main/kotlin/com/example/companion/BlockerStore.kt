package com.example.companion

import android.content.Context
import android.content.SharedPreferences

/**
 * What the blocker needs to remember between the app and the accessibility
 * service: which apps to intercept and which have a temporary pass.
 * Stored on the device only.
 */
object BlockerStore {
    private const val FILE = "blocker"
    private const val KEY_BLOCKED = "blocked"
    private const val KEY_PASS_PREFIX = "pass_until_"

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun blocked(context: Context): Set<String> =
        prefs(context).getStringSet(KEY_BLOCKED, emptySet()) ?: emptySet()

    fun setBlocked(context: Context, packages: Collection<String>) {
        prefs(context).edit().putStringSet(KEY_BLOCKED, packages.toSet()).apply()
    }

    /** Epoch millis until which [pkg] may be used without interception. */
    fun passUntil(context: Context, pkg: String): Long =
        prefs(context).getLong(KEY_PASS_PREFIX + pkg, 0L)

    fun grantPass(context: Context, pkg: String, minutes: Int) {
        val until = System.currentTimeMillis() + minutes * 60_000L
        prefs(context).edit().putLong(KEY_PASS_PREFIX + pkg, until).apply()
    }
}
