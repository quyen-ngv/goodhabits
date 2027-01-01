package com.luxofons.socius

// OFF since 2027-01-01: an APK from outside Play that asks for notification
// access is refused by Play Protect. To switch it on again, uncomment this
// file, the service in AndroidManifest.xml and "muting" / "setMuting" in
// MainActivity.kt, and put notification access back in docs/privacy.html and
// docs/RELEASE.md.
// import android.app.Notification
// import android.content.ComponentName
// import android.content.Context
// import android.content.Intent
// import android.os.Build
// import android.provider.Settings
// import android.service.notification.NotificationListenerService
// import android.service.notification.StatusBarNotification
//
// /**
//  * Takes away what the chosen apps put in the notification shade while they
//  * are kept shut. With a pass, a break or off the list they may notify again.
//  *
//  * It decides by the name of the app and the kind of notification alone. What
//  * a notification says is never read, kept or passed on.
//  */
// class MuteService : NotificationListenerService() {
//
//     override fun onListenerConnected() {
//         try {
//             activeNotifications?.forEach(::mute)
//         } catch (_: Exception) {
//             // The system was not ready; the next ones come one by one.
//         }
//     }
//
//     override fun onNotificationPosted(sbn: StatusBarNotification?) {
//         sbn?.let(::mute)
//     }
//
//     private fun mute(sbn: StatusBarNotification) {
//         // Not music, a call or anything else that runs right now.
//         if (!sbn.isClearable || sbn.notification.category in KEPT) return
//         if (!BlockerStore.isMuting(this)) return
//         if (!BlockerStore.isShut(this, sbn.packageName, System.currentTimeMillis())) return
//         try {
//             cancelNotification(sbn.key)
//         } catch (_: Exception) {
//         }
//     }
//
//     companion object {
//         private val KEPT = setOf(
//             Notification.CATEGORY_CALL,
//             "missed_call",
//             Notification.CATEGORY_ALARM,
//         )
//
//         private fun name(context: Context) = ComponentName(context, MuteService::class.java)
//
//         /** Whether the user let this app handle notifications. */
//         fun isAllowed(context: Context): Boolean =
//             Settings.Secure.getString(
//                 context.contentResolver,
//                 "enabled_notification_listeners",
//             ).orEmpty().split(":").any {
//                 ComponentName.unflattenFromString(it) == name(context)
//             }
//
//         fun openSettings(context: Context) {
//             if (Build.VERSION.SDK_INT >= 30) {
//                 try {
//                     context.startActivity(
//                         Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS)
//                             .putExtra(
//                                 Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
//                                 name(context).flattenToString(),
//                             )
//                             .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
//                     )
//                     return
//                 } catch (_: Exception) {
//                     // Some phones only have the list of every app.
//                 }
//             }
//             context.startActivity(
//                 Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
//                     .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
//             )
//         }
//     }
// }
