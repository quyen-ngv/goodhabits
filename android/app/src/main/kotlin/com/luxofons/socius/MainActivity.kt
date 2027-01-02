package com.luxofons.socius

import android.app.KeyguardManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {

    private var channel: MethodChannel? = null
    private var surfaces: MethodChannel? = null
    private var alarms: MethodChannel? = null

    /** The task that was already asked "are you up?" for this alarm. */
    private var askedAlready: Int? = null

    /** Listing apps and drawing their icons is too slow for the main thread. */
    private val worker = Executors.newSingleThreadExecutor()

    /** Set when the app was started cold by an interception. */
    private var pendingIntercept: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        pendingIntercept = takeInterceptPackage(intent)
        showOverLockScreen(intent)
        super.onCreate(savedInstanceState)
        // No system click on every button; the app is quiet.
        window.decorView.isSoundEffectsEnabled = false
    }

    /** A ringing alarm lights the screen and shows above the lock screen. */
    private fun showOverLockScreen(intent: Intent?) {
        val isAlarm = intent?.hasExtra(AlarmScheduler.EXTRA_TASK) == true ||
            AlarmRingService.ringing != null
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(isAlarm)
            setTurnScreenOn(isAlarm)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(::onMethodCall)
        }
        surfaces = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SURFACES).also {
            it.setMethodCallHandler(::onSurfaceCall)
        }
        runningSurfaces = surfaces
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCK)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canSet" -> inBackground(result) { LockScreen.canSet(this) }
                    "save" -> inBackground(result) {
                        LockScreen.save(this, call.arguments<Map<String, Any?>>().orEmpty())
                    }
                    "clear" -> inBackground(result) {
                        LockScreen.clear(this)
                        null
                    }
                    else -> result.notImplemented()
                }
            }
        alarms = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARMS).also {
            it.setMethodCallHandler(::onAlarmCall)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUTH)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "authenticate" -> authenticate(call.arguments as? String ?: "", result)
                    // Keeps papers out of screenshots and the list of recent apps.
                    "setPrivate" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        AlarmRingService.onRinging = { task ->
            runOnUiThread { alarms?.invokeMethod("onAlarm", task) }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        if (runningSurfaces === surfaces) runningSurfaces = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** The answer owed to the app while the screen lock is being asked for. */
    private var pendingAuth: MethodChannel.Result? = null

    /**
     * Asks for the fingerprint, the face or the screen lock. Answers true when
     * it was given, and when the phone has no lock, so there is nothing to ask.
     */
    private fun authenticate(title: String, result: MethodChannel.Result) {
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (keyguard == null || !keyguard.isDeviceSecure) {
            result.success(true)
            return
        }
        if (Build.VERSION.SDK_INT >= 30) {
            var isAnswered = false
            fun answer(isOwner: Boolean) {
                if (!isAnswered) {
                    isAnswered = true
                    result.success(isOwner)
                }
            }
            BiometricPrompt.Builder(this)
                .setTitle(title)
                .setAllowedAuthenticators(
                    BiometricManager.Authenticators.BIOMETRIC_WEAK or
                        BiometricManager.Authenticators.DEVICE_CREDENTIAL,
                )
                .build()
                .authenticate(
                    CancellationSignal(),
                    mainExecutor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(
                            outcome: BiometricPrompt.AuthenticationResult,
                        ) = answer(true)

                        override fun onAuthenticationError(code: Int, message: CharSequence) =
                            answer(false)
                    },
                )
            return
        }
        @Suppress("DEPRECATION")
        val intent = keyguard.createConfirmDeviceCredentialIntent(title, null)
        if (intent == null) {
            result.success(true)
            return
        }
        pendingAuth?.success(false)
        pendingAuth = result
        @Suppress("DEPRECATION")
        startActivityForResult(intent, AUTH_REQUEST)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == AUTH_REQUEST) {
            pendingAuth?.success(resultCode == RESULT_OK)
            pendingAuth = null
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private var isShown = false

    override fun onStart() {
        super.onStart()
        isShown = true
    }

    override fun onStop() {
        isShown = false
        // Off screen is the moment to change the icon on the home screen.
        LauncherIcon.applyWanted(this)
        super.onStop()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeInterceptPackage(intent)?.let { channel?.invokeMethod("onIntercept", it) }
        showOverLockScreen(intent)
        val task = intent.getIntExtra(AlarmScheduler.EXTRA_TASK, -1)
        if (task >= 0) alarms?.invokeMethod("onAlarm", task)
        takeAction(intent)?.let { surfaces?.invokeMethod("onLaunchAction", it) }
    }

    /** What a widget's button or the tile asked for; asking takes it away. */
    private fun takeAction(intent: Intent?): String? {
        val action = intent?.getStringExtra(EXTRA_ACTION)
        intent?.removeExtra(EXTRA_ACTION)
        return action
    }

    private fun onAlarmCall(call: MethodCall, result: MethodChannel.Result) {
        val task = call.argument<Int>("taskId") ?: -1
        when (call.method) {
            "setAlarm" -> {
                AlarmScheduler.set(
                    this,
                    taskId = task,
                    title = call.argument<String>("title").orEmpty(),
                    body = call.argument<String>("body").orEmpty(),
                    channelName = call.argument<String>("channelName") ?: "Alarms",
                    minutes = call.argument<Int>("minutes") ?: 0,
                    weekdays = call.argument<Int>("weekdays") ?: 127,
                    skipDays = call.argument<List<String>>("skipDays").orEmpty(),
                    onDay = call.argument<String>("onDay"),
                )
                result.success(null)
            }
            "cancelAlarm" -> {
                AlarmScheduler.cancel(
                    this,
                    task,
                    keepsCheck = call.argument<Boolean>("keepsCheck") ?: false,
                )
                if (AlarmRingService.ringing == task) {
                    // It rang a second time; asking once more would never end.
                    if (AlarmRingService.isAgain) askedAlready = task
                    stopRinging()
                }
                result.success(null)
            }
            "stopRinging" -> {
                stopRinging()
                result.success(null)
            }
            "ringingAlarm" -> result.success(
                AlarmRingService.ringing?.let {
                    mapOf("taskId" to it, "isAgain" to AlarmRingService.isAgain)
                },
            )
            "scheduleCheck" -> {
                if (askedAlready == task) {
                    askedAlready = null
                    result.success(null)
                    return
                }
                AlarmScheduler.scheduleCheck(
                    this,
                    taskId = task,
                    title = call.argument<String>("title").orEmpty(),
                    body = call.argument<String>("body").orEmpty(),
                    action = call.argument<String>("action").orEmpty(),
                    askAfterSeconds = call.argument<Int>("askAfterSeconds") ?: 300,
                    ringAfterSeconds = call.argument<Int>("ringAfterSeconds") ?: 120,
                )
                result.success(null)
            }
            "cancelCheck" -> {
                AlarmScheduler.cancelCheck(this, task)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun stopRinging() {
        AlarmRingService.stop(this)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(false)
            setTurnScreenOn(false)
        }
    }

    private fun takeInterceptPackage(intent: Intent?): String? {
        val pkg = intent?.getStringExtra(EXTRA_INTERCEPT_PACKAGE)
        intent?.removeExtra(EXTRA_INTERCEPT_PACKAGE)
        return pkg
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isServiceEnabled" -> result.success(isServiceEnabled())
            "openPermissionSettings" -> {
                BlockerWatchService.openSettings(this)
                result.success(null)
            }
            "installedTargets" -> {
                val candidates = call.argument<List<String>>("packages").orEmpty()
                result.success(installedTargets(candidates))
            }
            "launchableApps" -> inBackground(result) { launchableApps() }
            "appIcon" -> {
                val pkg = call.argument<String>("package")
                val size = call.argument<Int>("size") ?: 96
                if (pkg == null) {
                    result.error("bad_args", "package is required", null)
                    return
                }
                inBackground(result) { appIcon(pkg, size) }
            }
            "setSuspended" -> {
                BlockerStore.setSuspended(this, call.argument<Boolean>("suspended") == true)
                BlockerWatchService.sync(this)
                result.success(null)
            }
            "setPausedUntil" -> {
                BlockerStore.setPausedUntil(this, call.argument<Number>("until")?.toLong() ?: 0L)
                result.success(null)
            }
            // On only once the user has allowed it in the system settings.
            // OFF, see MuteService.kt. Null hides the switch in the app.
            "muting" -> result.success(null)
            // "muting" -> result.success(
            //     BlockerStore.isMuting(this) && MuteService.isAllowed(this),
            // )
            // "setMuting" -> {
            //     val muting = call.argument<Boolean>("muting") == true
            //     BlockerStore.setMuting(this, muting)
            //     if (muting && !MuteService.isAllowed(this)) MuteService.openSettings(this)
            //     result.success(null)
            // }
            "usage" -> {
                val from = call.argument<Number>("from")?.toLong() ?: 0L
                val to = call.argument<Number>("to")?.toLong() ?: 0L
                inBackground(result) {
                    SocialUse.between(this, from, to)
                        ?.mapValues { (it.value / 1000L).toInt() }
                }
            }
            "getBlockedPackages" -> result.success(BlockerStore.blocked(this).toList())
            "setBlockedPackages" -> {
                BlockerStore.setBlocked(this, call.argument<List<String>>("packages").orEmpty())
                BlockerWatchService.sync(this)
                result.success(null)
            }
            "setWindows" -> {
                BlockerStore.setWindows(
                    this,
                    call.argument<List<Map<String, Any?>>>("windows").orEmpty(),
                )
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

    private fun onSurfaceCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "updateWidget" -> {
                val args = call.arguments<Map<String, Any?>>().orEmpty()
                LauncherIcon.want(this, args["kind"] as? String)
                // The app hands this over as it is being left, so it may
                // arrive after the screen is already gone.
                if (!isShown) LauncherIcon.applyWanted(this)
                inBackground(result) {
                    WidgetStore.save(this, args)
                    TodayWidgetProvider.refreshAll(this)
                    null
                }
            }
            "startPass" -> {
                PassNotice.show(
                    this,
                    title = call.argument<String>("title").orEmpty(),
                    body = call.argument<String>("body").orEmpty(),
                    endsAt = call.argument<Number>("endsAt")?.toLong() ?: 0L,
                    channelName = call.argument<String>("channelName") ?: "Socius",
                )
                result.success(null)
            }
            "setFocusUntil" -> {
                BlockerStore.setFocusUntil(this, call.argument<Number>("until")?.toLong() ?: 0L)
                result.success(null)
            }
            "isScreenOn" -> result.success(
                (getSystemService(POWER_SERVICE) as PowerManager).isInteractive,
            )
            "endPass" -> {
                PassNotice.cancel(this)
                result.success(null)
            }
            "showQuickEntry" -> {
                QuickEntryNotice.enable(this, call.arguments<Map<String, Any?>>().orEmpty())
                result.success(null)
            }
            "hideQuickEntry" -> {
                QuickEntryNotice.disable(this)
                result.success(null)
            }
            "takeQuickEntries", "showQuickResult", "finishQuickEntry" ->
                QuickEntrySaver.onCall(this, call, result)
            "takeWidgetTicks" -> result.success(WidgetStore.takeTicks(this))
            "takeLaunchAction" -> {
                result.success(takeAction(intent))
            }
            else -> result.notImplemented()
        }
    }

    private fun <T> inBackground(result: MethodChannel.Result, work: () -> T) {
        worker.execute {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("failed", e.message, null) }
            }
        }
    }

    /**
     * Every app with an icon on the home screen, except this one and the
     * home screen itself: stepping in front of those would lock the user out.
     */
    private fun launchableApps(): List<Map<String, Any>> {
        val home = packageManager.resolveActivity(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),
            PackageManager.MATCH_DEFAULT_ONLY,
        )?.activityInfo?.packageName
        return packageManager
            .queryIntentActivities(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER), 0)
            .map { it.activityInfo.applicationInfo }
            .distinctBy { it.packageName }
            .filter { it.packageName != packageName && it.packageName != home }
            .filter { it.packageName !in essentialApps() }
            .map {
                mapOf(
                    "package" to it.packageName,
                    "label" to packageManager.getApplicationLabel(it).toString(),
                    "category" to
                        if (Build.VERSION.SDK_INT >= 26) it.category else ApplicationInfo.CATEGORY_UNDEFINED,
                )
            }
    }

    /**
     * The phone, the messages and the settings app: pausing those could keep
     * someone from calling for help or from switching the pause off.
     */
    private fun essentialApps(): Set<String> = setOfNotNull(
        (getSystemService(TELECOM_SERVICE) as? android.telecom.TelecomManager)?.defaultDialerPackage,
        android.provider.Telephony.Sms.getDefaultSmsPackage(this),
        packageManager.resolveActivity(
            Intent(android.provider.Settings.ACTION_SETTINGS),
            PackageManager.MATCH_DEFAULT_ONLY,
        )?.activityInfo?.packageName,
    )

    /** The icon of [pkg] as a PNG of [size] pixels, or null if it is gone. */
    private fun appIcon(pkg: String, size: Int): ByteArray? {
        val icon = try {
            packageManager.getApplicationIcon(pkg)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        icon.setBounds(0, 0, size, size)
        icon.draw(Canvas(bitmap))
        return ByteArrayOutputStream().use {
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
            it.toByteArray()
        }
    }

    override fun onDestroy() {
        AlarmRingService.onRinging = null
        worker.shutdown()
        super.onDestroy()
    }

    private fun isServiceEnabled(): Boolean = BlockerWatchService.isAllowed(this)

    /** A permission may have been given while the app was in the back. */
    override fun onResume() {
        super.onResume()
        BlockerWatchService.sync(this)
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
        const val EXTRA_ACTION = "socius_action"

        /** The way to the app while it is running, in front or in the back. */
        var runningSurfaces: MethodChannel? = null
            private set
        private const val CHANNEL = "companion/blocker"
        const val SURFACES = "companion/surfaces"
        private const val LOCK = "companion/lock"
        private const val ALARMS = "companion/alarms"
        private const val AUTH = "companion/auth"
        private const val AUTH_REQUEST = 4711
    }
}
