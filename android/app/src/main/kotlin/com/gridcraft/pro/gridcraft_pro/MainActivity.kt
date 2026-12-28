package com.gridcraft.pro.gridcraft_pro

import android.content.ContentValues
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.gridcraft.pro/export"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "exportImage" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val format = call.argument<String>("format") ?: "JPG"
                        val targetWidth = call.argument<Int>("width") ?: 2048
                        val targetHeight = call.argument<Int>("height") ?: 2048
                        val quality = call.argument<Int>("quality") ?: 90
                        val aiUpscale = call.argument<Boolean>("aiUpscale") ?: false
                        val filename = call.argument<String>("filename")
                            ?: "GridCraft_${System.currentTimeMillis()}.jpg"

                        if (bytes == null) {
                            result.error("INVALID_ARGS", "Missing image bytes", null)
                            return@setMethodCallHandler
                        }

                        executor.execute {
                            try {
                                val resMap = processAndSaveImage(
                                    bytes = bytes,
                                    format = format,
                                    targetWidth = targetWidth,
                                    targetHeight = targetHeight,
                                    quality = quality,
                                    aiUpscale = aiUpscale,
                                    filename = filename
                                )
                                runOnUiThread { result.success(resMap) }
                            } catch (e: Throwable) {
                                runOnUiThread {
                                    result.error("EXPORT_FAILED", e.message ?: "Unknown export error", null)
                                }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun processAndSaveImage(
        bytes: ByteArray,
        format: String,
        targetWidth: Int,
        targetHeight: Int,
        quality: Int,
        aiUpscale: Boolean,
        filename: String
    ): Map<String, Any> {
        val srcBitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
            ?: throw IllegalStateException("Failed to decode captured image")

        val safeW = targetWidth.coerceIn(256, 7680)
        val safeH = targetHeight.coerceIn(256, 7680)

        var scaledBitmap = if (srcBitmap.width != safeW || srcBitmap.height != safeH) {
            Bitmap.createScaledBitmap(srcBitmap, safeW, safeH, true)
        } else {
            srcBitmap
        }
        if (scaledBitmap != srcBitmap) {
            srcBitmap.recycle()
        }

        // Apply crisp contrast & clarity boost when AI 4K/8K Upscale Clarity is enabled
        if (aiUpscale) {
            val enhanced = Bitmap.createBitmap(scaledBitmap.width, scaledBitmap.height, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(enhanced)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            val cm = ColorMatrix(
                floatArrayOf(
                    1.06f, 0f, 0f, 0f, -4f,
                    0f, 1.06f, 0f, 0f, -4f,
                    0f, 0f, 1.06f, 0f, -4f,
                    0f, 0f, 0f, 1f, 0f
                )
            )
            paint.colorFilter = ColorMatrixColorFilter(cm)
            canvas.drawBitmap(scaledBitmap, 0f, 0f, paint)
            scaledBitmap.recycle()
            scaledBitmap = enhanced
        }

        val upperFmt = format.uppercase()
        val mimeType: String
        val compressFormat: Bitmap.CompressFormat
        when (upperFmt) {
            "PNG" -> {
                mimeType = "image/png"
                compressFormat = Bitmap.CompressFormat.PNG
            }
            "WEBP" -> {
                mimeType = "image/webp"
                compressFormat = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    if (quality >= 100) Bitmap.CompressFormat.WEBP_LOSSLESS else Bitmap.CompressFormat.WEBP_LOSSY
                } else {
                    @Suppress("DEPRECATION")
                    Bitmap.CompressFormat.WEBP
                }
            }
            else -> {
                mimeType = "image/jpeg"
                compressFormat = Bitmap.CompressFormat.JPEG
            }
        }

        val outStream = ByteArrayOutputStream()
        scaledBitmap.compress(compressFormat, quality.coerceIn(10, 100), outStream)
        val encodedBytes = outStream.toByteArray()

        val finalW = scaledBitmap.width
        val finalH = scaledBitmap.height
        scaledBitmap.recycle()

        // Save internal shareable copy
        val shareDir = File(filesDir, "exports")
        if (!shareDir.exists()) shareDir.mkdirs()
        val shareFile = File(shareDir, filename)
        FileOutputStream(shareFile).use { it.write(encodedBytes) }

        // Save directly to Android MediaStore Gallery (Pictures/GridCraftPro)
        var galleryPath = "Pictures/GridCraftPro/$filename"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, filename)
                put(MediaStore.Images.Media.MIME_TYPE, mimeType)
                put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/GridCraftPro")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            if (uri != null) {
                resolver.openOutputStream(uri)?.use { it.write(encodedBytes) }
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
                galleryPath = uri.toString()
            }
        } else {
            @Suppress("DEPRECATION")
            val picDir = File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                "GridCraftPro"
            )
            if (!picDir.exists()) picDir.mkdirs()
            val outFile = File(picDir, filename)
            FileOutputStream(outFile).use { it.write(encodedBytes) }
            galleryPath = outFile.absolutePath
        }

        return mapOf(
            "sharePath" to shareFile.absolutePath,
            "galleryPath" to galleryPath,
            "width" to finalW,
            "height" to finalH,
            "sizeBytes" to encodedBytes.size,
            "format" to upperFmt
        )
    }
}
