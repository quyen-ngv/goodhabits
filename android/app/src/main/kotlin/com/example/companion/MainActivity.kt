package com.example.companion

import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private var channel: MethodChannel? = null

    /** Set when the app was started cold by an interception. */
    private var pendingIntercept: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        pendingIntercept = takeInterceptPackage(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(::onMethodCall)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeInterceptPackage(intent)?.let { channel?.invokeMethod("onIntercept", it) }
    }

    private fun takeInterceptPackage(intent: Intent?): String? {
        val pkg = intent?.getStringExtra(EXTRA_INTERCEPT_PACKAGE)
        intent?.removeExtra(EXTRA_INTERCEPT_PACKAGE)
        return pkg
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isServiceEnabled" -> result.success(isServiceEnabled())
            "openAccessibilitySettings" -> {
                startActivity(
                    Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                result.success(null)
            }
            "installedTargets" -> {
                val candidates = call.argument<List<String>>("packages").orEmpty()
                result.success(installedTargets(candidates))
            }
            "getBlockedPackages" -> result.success(BlockerStore.blocked(this).toList())
            "setBlockedPackages" -> {
                BlockerStore.setBlocked(this, call.argument<List<String>>("packages").orEmpty())
                result.success(null)
            }
            "grantPass" -> {
                val pkg = call.argument<String>("package")
                val minutes = call.argument<Int>("minutes")
                if (pkg == null || minutes == null) {
                    result.error("bad_args", "package and minutes are required", null)
                    return
                }
                BlockerStore.grantPass(this, pkg, minutes)
                packageManager.getLaunchIntentForPackage(pkg)?.let(::startActivity)
                result.success(null)
            }
            "goHome" -> {
                startActivity(
                    Intent(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_HOME)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                result.success(null)
            }
            "consumePendingIntercept" -> {
                result.success(pendingIntercept)
                pendingIntercept = null
            }
            else -> result.notImplemented()
        }
    }

    private fun isServiceEnabled(): Boolean {
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false
        val mine = ComponentName(this, BlockerAccessibilityService::class.java)
        return enabled.split(':').any { ComponentName.unflattenFromString(it) == mine }
    }

    /** The subset of [candidates] installed on this phone, with display names. */
    private fun installedTargets(candidates: List<String>): List<Map<String, String>> =
        candidates.mapNotNull { pkg ->
            try {
                val info = packageManager.getApplicationInfo(pkg, 0)
                mapOf(
                    "package" to pkg,
                    "label" to packageManager.getApplicationLabel(info).toString(),
                )
            } catch (_: PackageManager.NameNotFoundException) {
                null
            }
        }

    companion object {
        const val EXTRA_INTERCEPT_PACKAGE = "intercept_package"
        private const val CHANNEL = "companion/blocker"
    }
}
