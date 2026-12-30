package com.example.companion

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent

/**
 * Notices when one of the apps the user chose comes to the foreground and
 * brings the companion in front of it. It only looks at which app is open;
 * it never reads what is on the screen.
 */
class BlockerAccessibilityService : AccessibilityService() {

    private val handler = Handler(Looper.getMainLooper())
    private val expiryChecks = HashMap<String, Runnable>()
    private var foregroundPackage: String? = null
    private var lastInterceptPackage: String? = null
    private var lastInterceptAt = 0L

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return
        if (isOverlayPackage(pkg)) return
        foregroundPackage = pkg
        evaluate(pkg)
    }

    override fun onInterrupt() = Unit

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        expiryChecks.clear()
        super.onDestroy()
    }

    private fun evaluate(pkg: String) {
        if (pkg !in BlockerStore.blocked(this)) return
        val remaining = BlockerStore.passUntil(this, pkg) - System.currentTimeMillis()
        if (remaining > 0) {
            scheduleExpiryCheck(pkg, remaining)
        } else {
            intercept(pkg)
        }
    }

    /** When a pass runs out while the app is still open, step in again. */
    private fun scheduleExpiryCheck(pkg: String, delayMillis: Long) {
        expiryChecks.remove(pkg)?.let(handler::removeCallbacks)
        val check = Runnable {
            expiryChecks.remove(pkg)
            if (foregroundPackage == pkg) evaluate(pkg)
        }
        expiryChecks[pkg] = check
        handler.postDelayed(check, delayMillis + EXPIRY_SLACK_MILLIS)
    }

    private fun intercept(pkg: String) {
        val now = System.currentTimeMillis()
        // One app launch produces several window events; act on the first.
        if (pkg == lastInterceptPackage && now - lastInterceptAt < DEBOUNCE_MILLIS) return
        lastInterceptPackage = pkg
        lastInterceptAt = now

        val intent = Intent(this, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_INTERCEPT_PACKAGE, pkg)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
        startActivity(intent)
    }

    /** The status bar and the keyboard draw over apps without replacing them. */
    private fun isOverlayPackage(pkg: String): Boolean {
        if (pkg == SYSTEM_UI_PACKAGE) return true
        val keyboard = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.DEFAULT_INPUT_METHOD,
        )
        return keyboard != null && keyboard.substringBefore('/') == pkg
    }

    private companion object {
        const val SYSTEM_UI_PACKAGE = "com.android.systemui"
        const val DEBOUNCE_MILLIS = 1_500L
        const val EXPIRY_SLACK_MILLIS = 500L
    }
}
