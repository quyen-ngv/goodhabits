package com.luxofons.socius

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

/**
 * Makes the icon on the home screen show the character the user chose.
 *
 * Android has no way to redraw an icon; the manifest holds one entry point
 * per character, each with its own icon, and exactly one is switched on.
 */
object LauncherIcon {
    private const val FILE = "launcher_icon"
    private const val KEY_WANTED = "wanted"
    private const val KEY_SHOWN = "shown"
    private const val DEFAULT = "pebble"

    /** Characters with an icon of their own; the others keep the first. */
    private val kinds = listOf(
        "cat", "bunny", "bear", "chick", "puppy", "fox",
        "penguin", "axolotl", "cloud", "ghost", "drop",
    )

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    /** Remembers which character the icon should show. */
    fun want(context: Context, kind: String?) {
        prefs(context).edit().putString(KEY_WANTED, kind).apply()
    }

    /**
     * Switches the icon if it shows another character than the wanted one.
     * Call it while the app is not on screen: some home screens close an
     * app whose icon changes.
     */
    fun applyWanted(context: Context) {
        val prefs = prefs(context)
        val wanted = prefs.getString(KEY_WANTED, null)?.takeIf { it in kinds } ?: DEFAULT
        if (wanted == prefs.getString(KEY_SHOWN, DEFAULT)) return

        val pm = context.packageManager
        fun set(kind: String, isOn: Boolean) {
            val name = if (kind == DEFAULT) "Launcher" else "Launcher" + kind.replaceFirstChar(Char::uppercase)
            pm.setComponentEnabledSetting(
                ComponentName(context.packageName, "${context.packageName}.$name"),
                if (isOn) {
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                } else {
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                },
                PackageManager.DONT_KILL_APP,
            )
        }
        try {
            // On first, so there is never a moment without an icon.
            set(wanted, true)
            (kinds + DEFAULT).filter { it != wanted }.forEach { set(it, false) }
            prefs.edit().putString(KEY_SHOWN, wanted).apply()
        } catch (_: Exception) {
            // The icon stays as it is; the next time the app is left tries again.
        }
    }
}
