package app.ajansfinans.ajans_finans

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Yedek dosyası için Android'in kendi "Kaydet" ve "Aç" pencereleri
// (Storage Access Framework). Klasörü kişi seçer; dosya izni gerekmez.
class MainActivity : FlutterActivity() {
    private var bekleyen: MethodChannel.Result? = null
    private var yazilacak: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ajans_finans/yedek")
            .setMethodCallHandler { call, result ->
                if (bekleyen != null) {
                    result.error("mesgul", "Başka bir pencere açık", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "kaydet" -> {
                        yazilacak = call.argument<String>("metin")
                        bekleyen = result
                        val i = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, call.argument<String>("ad"))
                        }
                        startActivityForResult(i, KAYDET)
                    }
                    "ac" -> {
                        bekleyen = result
                        val i = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            // JSON dosyaları bazı klasörlerde farklı türle görünür.
                            type = "*/*"
                        }
                        startActivityForResult(i, AC)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("FlutterActivity bu yolu kullanıyor")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != KAYDET && requestCode != AC) return
        val result = bekleyen ?: return
        bekleyen = null
        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        val metin = yazilacak
        yazilacak = null
        // Dosya işi ana iş parçacığını tutmasın.
        Thread {
            try {
                val cevap: Any? = when {
                    uri == null -> if (requestCode == KAYDET) false else null
                    requestCode == KAYDET -> {
                        contentResolver.openOutputStream(uri, "wt")!!.use {
                            it.write((metin ?: "").toByteArray(Charsets.UTF_8))
                        }
                        true
                    }
                    else -> contentResolver.openInputStream(uri)!!.use { s ->
                        val bayt = s.readBytes()
                        if (bayt.size > SINIR) throw IllegalStateException("Dosya çok büyük")
                        String(bayt, Charsets.UTF_8)
                    }
                }
                runOnUiThread { result.success(cevap) }
            } catch (e: Exception) {
                runOnUiThread { result.error("dosya", e.message, null) }
            }
        }.start()
    }

    companion object {
        private const val KAYDET = 4101
        private const val AC = 4102
        private const val SINIR = 50 * 1024 * 1024
    }
}
