package es.lpgaratzen.docvault.doc_vault_scanner

import android.app.Activity
import android.content.IntentSender
import android.net.Uri
import android.os.Bundle
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContracts
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterFragmentActivity() {

    private val channelName = "es.lpgaratzen.docvault/scanner"
    private var pendingResult: MethodChannel.Result? = null
    private lateinit var scannerLauncher: ActivityResultLauncher<IntentSenderRequest>

    override fun onCreate(savedInstanceState: Bundle?) {
        scannerLauncher = registerForActivityResult(
            ActivityResultContracts.StartIntentSenderForResult()
        ) { result ->
            val callback = pendingResult
            pendingResult = null
            if (callback == null) return@registerForActivityResult

            if (result.resultCode != Activity.RESULT_OK || result.data == null) {
                callback.success(null)
                return@registerForActivityResult
            }

            val scanResult = GmsDocumentScanningResult.fromActivityResultIntent(result.data)
            if (scanResult == null) {
                callback.success(null)
                return@registerForActivityResult
            }

            try {
                val cacheDir = File(cacheDir, "mlkit_scan_tmp").apply { mkdirs() }
                val stamp = System.currentTimeMillis()

                val pdfUri: Uri? = scanResult.pdf?.uri
                val pdfPath: String? = pdfUri?.let {
                    copyUriToFile(it, File(cacheDir, "scan_$stamp.pdf"))
                }

                val pagePaths = mutableListOf<String>()
                scanResult.pages?.forEachIndexed { idx, page ->
                    val copied = copyUriToFile(
                        page.imageUri,
                        File(cacheDir, "page_${stamp}_$idx.jpg")
                    )
                    if (copied != null) pagePaths.add(copied)
                }

                callback.success(
                    mapOf(
                        "pdfPath" to pdfPath,
                        "pagePaths" to pagePaths
                    )
                )
            } catch (e: Exception) {
                callback.error("SCAN_COPY_ERROR", e.message, null)
            }
        }

        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "scanDocument") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingResult != null) {
                    result.error("BUSY", "Ya hay un escaneo en curso", null)
                    return@setMethodCallHandler
                }

                pendingResult = result

                val options = GmsDocumentScannerOptions.Builder()
                    .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
                    .setResultFormats(
                        GmsDocumentScannerOptions.RESULT_FORMAT_JPEG,
                        GmsDocumentScannerOptions.RESULT_FORMAT_PDF
                    )
                    .setGalleryImportAllowed(true)
                    .build()

                GmsDocumentScanning.getClient(options)
                    .getStartScanIntent(this)
                    .addOnSuccessListener { intentSender: IntentSender ->
                        val request = IntentSenderRequest.Builder(intentSender).build()
                        scannerLauncher.launch(request)
                    }
                    .addOnFailureListener { e ->
                        pendingResult = null
                        result.error("SCAN_START_ERROR", e.message, null)
                    }
            }
    }

    private fun copyUriToFile(uri: Uri, dest: File): String? {
        contentResolver.openInputStream(uri)?.use { input ->
            FileOutputStream(dest).use { output ->
                input.copyTo(output)
            }
            return dest.absolutePath
        }
        return null
    }
}
