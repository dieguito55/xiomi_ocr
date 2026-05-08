package com.xiomi.xiomi

import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.view.View
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val actionOcrTest = "com.xiomi.xiomi.OCR_TEST"
        private const val actionOcrCaseRealTest = "com.xiomi.xiomi.OCR_TEST_CASE_REAL"
        private const val actionOcrCase2RealTest = "com.xiomi.xiomi.OCR_TEST_CASE2_REAL"
        private const val logTag = "XiomiOcrTest"
    }

    private val channelName = "xiomi/ocr"
    private val executor = Executors.newSingleThreadExecutor()
    private var ocr: NativeOcr? = null
    private var ocrTestAsset: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        hideSystemNavigation()
        markOcrTestIfRequested(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        markOcrTestIfRequested(intent)
        maybeRunOcrTest()
    }

    override fun onResume() {
        super.onResume()
        hideSystemNavigation()
        maybeRunOcrTest()
    }

    private fun hideSystemNavigation() {
        @Suppress("DEPRECATION")
        window.decorView.systemUiVisibility = (
            View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                or View.SYSTEM_UI_FLAG_FULLSCREEN
                or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                or View.SYSTEM_UI_FLAG_LAYOUT_STABLE
            )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "processDniImage" -> {
                    val imagePath = call.argument<String>("imagePath")
                    if (imagePath.isNullOrBlank()) {
                        result.error("INVALID_IMAGE", "La ruta de imagen está vacía.", null)
                        return@setMethodCallHandler
                    }
                    executor.execute {
                        try {
                            val engine = ocr ?: NativeOcr(applicationContext).also { ocr = it }
                            val response = engine.processDniImage(imagePath)
                            runOnUiThread { result.success(response) }
                        } catch (error: Throwable) {
                            runOnUiThread {
                                result.error("OCR_FAILED", error.message ?: "Error ejecutando PaddleOCR offline", null)
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        maybeRunOcrTest()
    }

    private fun markOcrTestIfRequested(intent: Intent?) {
        when (intent?.action) {
            actionOcrTest -> {
                ocrTestAsset = "sample"
                Log.i(logTag, "OCR sample test requested")
            }
            actionOcrCaseRealTest -> {
                ocrTestAsset = "casoreal"
                Log.i(logTag, "OCR real-case test requested")
            }
            actionOcrCase2RealTest -> {
                ocrTestAsset = "caso2real"
                Log.i(logTag, "OCR real-case 2 test requested")
            }
        }
    }

    private fun maybeRunOcrTest() {
        val asset = ocrTestAsset ?: return
        ocrTestAsset = null
        executor.execute {
            try {
                val engine = ocr ?: NativeOcr(applicationContext).also { ocr = it }
                val sample = when (asset) {
                    "casoreal" -> engine.copyBundledCaseRealImage()
                    "caso2real" -> engine.copyBundledCase2RealImage()
                    else -> engine.copyBundledSampleImage()
                }
                val response = engine.processDniImage(sample.absolutePath)
                Log.i(logTag, "asset=$asset")
                Log.i(logTag, "sample=${sample.absolutePath}")
                Log.i(logTag, "boxes=${response["boxes"]} elapsedMs=${response["elapsedMs"]} bestVariant=${response["bestVariant"]}")
                Log.i(logTag, "text=${response["text"]}")
                Log.i(logTag, "visualizedPath=${response["visualizedPath"]}")
                File(applicationContext.filesDir, "ocr_test_${asset}_result.txt").writeText(
                    """
                    asset=$asset
                    sample=${sample.absolutePath}
                    boxes=${response["boxes"]}
                    elapsedMs=${response["elapsedMs"]}
                    bestVariant=${response["bestVariant"]}
                    visualizedPath=${response["visualizedPath"]}
                    text=${response["text"]}
                    mlkitLayers=${response["mlkitLayersJson"]}
                    mlkitText=${response["mlkitText"]}
                    nativeText=${response["nativeText"]}
                    raw=${response["raw"]}
                    """.trimIndent()
                )
            } catch (error: Throwable) {
                Log.e(logTag, "OCR_TEST_FAILED", error)
                File(applicationContext.filesDir, "ocr_test_${asset}_result.txt").writeText(
                    "OCR_TEST_FAILED\n${error.stackTraceToString()}"
                )
            }
        }
    }

    override fun onDestroy() {
        ocr?.release()
        executor.shutdown()
        super.onDestroy()
    }
}
