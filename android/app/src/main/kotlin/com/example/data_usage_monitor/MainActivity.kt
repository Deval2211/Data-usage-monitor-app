package com.example.data_usage_monitor

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Process
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import com.example.data_usage_monitor.ForegroundService

class MainActivity : FlutterActivity() {
	private val CHANNEL = "com.example.data_usage_monitor/network_stats"
	private val EVENT_CHANNEL = "com.example.data_usage_monitor/foreground_events"

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			when (call.method) {
				"checkUsageAccess" -> {
					val hasAccess = checkUsageStatsPermission()
					result.success(hasAccess)
				}
				"requestUsageAccess" -> {
					// open usage access settings
					val intent = Intent(android.provider.Settings.ACTION_USAGE_ACCESS_SETTINGS)
					startActivity(intent)
					result.success(true)
				}
				"startForegroundService" -> {
					val svc = Intent(this, ForegroundService::class.java)
					startForegroundService(svc)
					result.success(true)
				}
				"stopForegroundService" -> {
					val svc = Intent(this, ForegroundService::class.java)
					stopService(svc)
					result.success(true)
				}
				else -> result.notImplemented()
			}
		}

		EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(object : EventChannel.StreamHandler {
			override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
				// ForegroundService will post intents/broadcasts; for simplicity, no-op here
			}

			override fun onCancel(arguments: Any?) {}
		})
	}

	private fun checkUsageStatsPermission(): Boolean {
		val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
		val mode = appOps.checkOpNoThrow(
			AppOpsManager.OPSTR_GET_USAGE_STATS,
			Process.myUid(),
			packageName
		)
		return mode == AppOpsManager.MODE_ALLOWED
	}
}
