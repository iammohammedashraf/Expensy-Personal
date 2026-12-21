package com.ma.expensy

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Bridges the "Quick Add Transaction" home screen widget tap to Dart.
 *
 * No `home_widget` plugin dependency is used here (see HOMESCREEN_WIDGET.md
 * §4.1/§4.2) — this is a plain MethodChannel + EventChannel pair, since the
 * widget only ever needs to signal "open Add Transaction", not exchange any
 * app data. Two channels are used because the two cases are genuinely
 * different android lifecycles:
 *   - Cold start:  Dart asks for the launch intent's extra once, at startup.
 *   - Warm start:  the Activity is already alive; a new Intent arrives via
 *                  onNewIntent() and must be *pushed* to Dart as a stream
 *                  event instead, since Dart isn't calling anything at that
 *                  point.
 */
class MainActivity : FlutterActivity() {
    private val methodChannelName = "com.ma.expensy/quick_add"
    private val eventChannelName = "com.ma.expensy/quick_add_stream"
    private var eventSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Cold-start case: Dart calls this once at startup to read the
        // route extra the launching Intent (if any) was created with.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInitialRoute") {
                    result.success(extractRoute(intent))
                } else {
                    result.notImplemented()
                }
            }

        // The updater. It needs three things from Android and nothing else:
        // whether this app may start an install, the one system screen that
        // grants that, and the hand-off of a downloaded file to the package
        // installer. The confirmation that follows is Android's own.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qirsh/updater")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstall" -> {
                        result.success(
                            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O)
                                packageManager.canRequestPackageInstalls()
                            else true
                        )
                    }
                    "openInstallSettings" -> {
                        try {
                            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                                val intent = Intent(
                                    android.provider.Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    android.net.Uri.parse("package:$packageName")
                                )
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("no_settings", e.message, null)
                        }
                    }
                    "packageOf" -> {
                        val path = call.argument<String>("path")
                        if (path == null) {
                            result.error("no_path", "no file to read", null)
                        } else {
                            try {
                                // The id the APK declares, read from the archive
                                // without installing it. A build with another id is
                                // another app, and the caller refuses it.
                                val info = packageManager.getPackageArchiveInfo(
                                    path,
                                    android.content.pm.PackageManager.GET_ACTIVITIES
                                )
                                result.success(info?.packageName)
                            } catch (e: Exception) {
                                result.error("unreadable", e.message, null)
                            }
                        }
                    }
                    "install" -> {
                        val path = call.argument<String>("path")
                        if (path == null) {
                            result.error("no_path", "no file to install", null)
                        } else {
                            try {
                                val file = java.io.File(path)
                                if (!file.exists()) {
                                    result.error("missing", "the downloaded file is gone", null)
                                    return@setMethodCallHandler
                                }
                                val uri = androidx.core.content.FileProvider.getUriForFile(
                                    this@MainActivity,
                                    "$packageName.updater",
                                    file
                                )
                                val intent = Intent(Intent.ACTION_VIEW).apply {
                                    setDataAndType(
                                        uri,
                                        "application/vnd.android.package-archive"
                                    )
                                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                                result.success(true)
                            } catch (e: Exception) {
                                // A package signed with another key is refused by
                                // Android itself, not here; what arrives here is a
                                // file that could not be handed over at all.
                                result.error("install_failed", e.message, null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // Warm-start case: app already running, widget tapped again ->
        // onNewIntent fires below and is forwarded here as a stream event.
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = extractRoute(intent)
        if (route != null) {
            eventSink?.success(route)
        }
    }

    private fun extractRoute(intent: Intent?): String? {
        if (intent == null) return null
        val extraRoute = intent.getStringExtra(QuickAddWidgetProvider.EXTRA_ROUTE)
        if (extraRoute != null) return extraRoute

        return when (intent.action) {
            "com.ma.expensy.ACTION_ADD_EXPENSE" -> "expense"
            "com.ma.expensy.ACTION_ADD_INCOME" -> "income"
            "com.ma.expensy.ACTION_TRANSFER" -> "transfer"
            "com.ma.expensy.ACTION_PRESETS" -> "presets"
            "com.ma.expensy.ACTION_QUICK_ADD" -> "quick_add_transaction"
            else -> null
        }
    }
}
