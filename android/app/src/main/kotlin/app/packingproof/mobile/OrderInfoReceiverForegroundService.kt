package app.packingproof.mobile

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.IBinder
import androidx.core.app.NotificationCompat

class OrderInfoReceiverForegroundService : Service() {
    override fun onCreate() {
        super.onCreate()
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                "Nhận đơn hàng",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Nhận thông tin đơn hàng qua mạng nội bộ khi làm việc"
                setShowBadge(false)
            },
        )
        startForeground(
            NOTIFICATION_ID,
            NotificationCompat.Builder(this, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("Đang nhận thông tin đơn hàng")
                .setContentText("Chỉ nhận dữ liệu script Tampermonkey qua mạng nội bộ")
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setOngoing(true)
                .setSilent(true)
                .build(),
        )
        OrderInfoReceiverRuntime.start(applicationContext)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_NOT_STICKY

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val CHANNEL_ID = "order_info_receiver"
        private const val NOTIFICATION_ID = 5281
    }
}
