package PLACEHOLDER

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// Системные окна «Сохранить файл» и «Выбрать файл» для экспорта и импорта сохранений.
class MainActivity : FlutterActivity() {
    private val channelName = "nodeflow/files"
    private val saveRequest = 7101
    private val openRequest = 7102

    private var pendingResult: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result -> handle(call, result) }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error("busy", "Another file operation is in progress", null)
            return
        }
        when (call.method) {
            "saveFile" -> {
                val name = call.argument<String>("name") ?: "nodeflow.json"
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null) {
                    result.error("no_data", "No data to save", null)
                    return
                }
                pendingResult = result
                pendingBytes = bytes
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
                intent.addCategory(Intent.CATEGORY_OPENABLE)
                intent.type = "application/json"
                intent.putExtra(Intent.EXTRA_TITLE, name)
                startActivityForResult(intent, saveRequest)
            }
            "pickFile" -> {
                pendingResult = result
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
                intent.addCategory(Intent.CATEGORY_OPENABLE)
                intent.type = "*/*"
                startActivityForResult(intent, openRequest)
            }
            else -> result.notImplemented()
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != saveRequest && requestCode != openRequest) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingResult
        val bytes = pendingBytes
        pendingResult = null
        pendingBytes = null
        if (result == null) return

        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        if (uri == null) {
            // выбор отменён
            if (requestCode == saveRequest) result.success(false) else result.success(null)
            return
        }
        try {
            if (requestCode == saveRequest) {
                contentResolver.openOutputStream(uri, "wt")?.use { it.write(bytes ?: ByteArray(0)) }
                result.success(true)
            } else {
                val read = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                result.success(read)
            }
        } catch (e: Exception) {
            result.error("io", e.message, null)
        }
    }
}
