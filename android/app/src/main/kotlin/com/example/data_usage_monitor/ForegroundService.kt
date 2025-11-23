package com.example.data_usage_monitor

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.os.Handler
import android.os.Looper
import android.net.TrafficStats
import androidx.core.app.NotificationCompat

class ForegroundService : Service() {
    private val CHANNEL_ID = "data_usage_monitor_channel"
    private val handler = Handler(Looper.getMainLooper())
    private var lastRx: Long = 0
    private var lastTx: Long = 0

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        lastRx = TrafficStats.getTotalRxBytes()
        lastTx = TrafficStats.getTotalTxBytes()
        startForeground(1, buildNotification("Starting...", ""))
        handler.postDelayed(runnable, 2000)
    }

    private val runnable = object : Runnable {
        override fun run() {
            val rx = TrafficStats.getTotalRxBytes()
            val tx = TrafficStats.getTotalTxBytes()
            val dRx = rx - lastRx
            val dTx = tx - lastTx
            lastRx = rx
            lastTx = tx
            val downKb = dRx / 2 / 1024
            val upKb = dTx / 2 / 1024
            val todayBytes = rx + tx // placeholder; actual per-day aggregation in worker
            val notif = buildNotification("Down: ${downKb} KB/s    Up: ${upKb} KB/s", "Today: ${todayBytes/1000000} MB")
            val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(1, notif)
            handler.postDelayed(this, 2000)
        }
    }

    private fun buildNotification(line1: String, line2: String): Notification {
        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Data Usage Monitor")
            .setContentText(line1)
            .setStyle(NotificationCompat.BigTextStyle().bigText("$line1\n$line2"))
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setOngoing(true)
        return builder.build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(CHANNEL_ID, "Data Usage Monitor", NotificationManager.IMPORTANCE_LOW)
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(channel)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacks(runnable)
    }
}
