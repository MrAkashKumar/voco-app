package app.voco.voco

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.StatFs
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "voco/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "prepare" -> result.success(null) // Backup policy is set by the manifest.
                    "freeBytes" -> reportAvailableSpace(result)
                    "settings" -> openSettings(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun reportAvailableSpace(result: MethodChannel.Result) {
        try {
            result.success(StatFs(filesDir.absolutePath).availableBytes)
        } catch (_: IllegalArgumentException) {
            result.error("storage", "Could not check available space.", null)
        }
    }

    private fun openSettings(result: MethodChannel.Result) {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
        try {
            startActivity(intent)
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("settings", "Open Voco in device settings.", null)
        } catch (_: SecurityException) {
            result.error("settings", "App settings are restricted on this device.", null)
        }
    }
}
