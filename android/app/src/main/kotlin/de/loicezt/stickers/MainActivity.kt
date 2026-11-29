package de.loicezt.stickers

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import android.provider.Settings
import androidx.annotation.NonNull
import androidx.annotation.RequiresApi
import androidx.core.content.FileProvider
import de.loicezt.stickers.video.CropAndScale
import de.loicezt.stickers.video.OverlayAndEncode
import de.loicezt.stickers.video.WebPConfig
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch
import java.io.File

class MainActivity : FlutterActivity() {
    private val METHOD_CHANNEL_NAME = "de.loicezt.stickers/methods"
    private val UPDATE_CHANNEL_NAME = "de.loicezt.stickers/updater"
    private val WHATSAPP_PICKER_CHANNEL_NAME = "de.loicezt.stickers/whatsapp_picker"
    private val TRIM_CHANNEL_NAME = "de.loicezt.stickers/progress_trim"
    private val ECODE_CHANNEL_NAME = "de.loicezt.stickers/progress_encode"
    private val REQUEST_WHATSAPP_STICKERS = 304
    private val REQUEST_WHATSAPP_STICKER_FOLDER = 305

    private lateinit var cropAndScale: CropAndScale
    private lateinit var overlayAndEncode: OverlayAndEncode
    private var pendingWhatsAppStickerResult: MethodChannel.Result? = null
    private var pendingWhatsAppFolderResult: MethodChannel.Result? = null
    private val scope = CoroutineScope(
        Dispatchers.Main + SupervisorJob()
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        cropAndScale = CropAndScale()
        overlayAndEncode = OverlayAndEncode()

        // 1. Setup the MethodChannel to receive commands from Flutter
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            METHOD_CHANNEL_NAME
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startTrim" -> {
                    val args = call.arguments as Map<String, String>
                    val inputFile = File(args["inputFile"]!!)
                    val outputFile = File(args["outputFile"]!!)
                    val startTimeUs = args["startTimeUs"]!!.toLong()
                    val endTimeUs = args["endTimeUs"]!!.toLong()
                    cropAndScale.start(inputFile, outputFile, startTimeUs, endTimeUs, 24)
                    result.success(null)
                }

                "startOverlay" -> {
                    val args = call.arguments as? Map<*, *>;
                    if (args == null) {
                        result.error("INVALID_ARGUMENTS", "Arguments must be a map", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val videoFile = File(args["videoFile"]!! as String)
                        val overlayFile = File(args["overlayFile"]!! as String)
                        val outputFile = File(args["outputFile"]!! as String)
                        overlayAndEncode.start(
                            videoFile,
                            overlayFile,
                            outputFile,
                            WebPConfig.fromMap(args["config"]!! as Map<*, *>),
                            args["fps"]!! as Int
                        )
                        result.success(null)
                    } catch (e: NullPointerException) {
                        result.error(
                            "MISSING_ARGUMENT",
                            "Missing a required file path argument.",
                            null
                        )
                    }
                }

                "cancelOverlay" -> {
                    overlayAndEncode.cancel()
                    result.success(null)
                }

                "cancelTrim" -> {
                    cropAndScale.cancel()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UPDATE_CHANNEL_NAME
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "canInstallPackages" -> {
                    result.success(
                        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                            packageManager.canRequestPackageInstalls()
                    )
                }

                "openInstallSettings" -> {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:$packageName")
                    )
                    startActivity(intent)
                    result.success(null)
                }

                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrBlank()) {
                        result.error("INVALID_ARGUMENTS", "Missing APK path", null)
                        return@setMethodCallHandler
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                        !packageManager.canRequestPackageInstalls()
                    ) {
                        result.error(
                            "INSTALL_PERMISSION_REQUIRED",
                            "Install unknown apps permission is required",
                            null
                        )
                        return@setMethodCallHandler
                    }
                    val file = File(path)
                    if (!file.exists()) {
                        result.error("FILE_NOT_FOUND", "APK not found: $path", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val uri = FileProvider.getUriForFile(
                            this,
                            "$packageName.fileprovider",
                            file
                        )
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(
                                uri,
                                "application/vnd.android.package-archive"
                            )
                            addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                    Intent.FLAG_ACTIVITY_NEW_TASK
                            )
                        }
                        startActivity(intent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("INSTALL_FAILED", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WHATSAPP_PICKER_CHANNEL_NAME
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickStickers" -> {
                    if (pendingWhatsAppStickerResult != null) {
                        result.error("ALREADY_ACTIVE", "Picker already open", null)
                        return@setMethodCallHandler
                    }
                    pendingWhatsAppStickerResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                        try {
                            putExtra(
                                DocumentsContract.EXTRA_INITIAL_URI,
                                DocumentsContract.buildDocumentUri(
                                    "com.android.externalstorage.documents",
                                    "primary:Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Sticker Packs"
                                )
                            )
                        } catch (_: Exception) {
                            // Fall back to the last DocumentsUI location.
                        }
                    }
                    try {
                        startActivityForResult(intent, REQUEST_WHATSAPP_STICKERS)
                    } catch (e: Exception) {
                        pendingWhatsAppStickerResult = null
                        result.error("PICKER_FAILED", e.message, null)
                    }
                }

                "pickStickerFolder" -> {
                    if (pendingWhatsAppFolderResult != null) {
                        result.error("ALREADY_ACTIVE", "Picker already open", null)
                        return@setMethodCallHandler
                    }
                    pendingWhatsAppFolderResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                        addFlags(
                            Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                        )
                        try {
                            putExtra(
                                DocumentsContract.EXTRA_INITIAL_URI,
                                DocumentsContract.buildTreeDocumentUri(
                                    "com.android.externalstorage.documents",
                                    "primary:Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Sticker Packs"
                                )
                            )
                        } catch (_: Exception) {
                            // Fall back to the last DocumentsUI location.
                        }
                    }
                    try {
                        startActivityForResult(
                            intent,
                            REQUEST_WHATSAPP_STICKER_FOLDER
                        )
                    } catch (e: Exception) {
                        pendingWhatsAppFolderResult = null
                        result.error("PICKER_FAILED", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }

        // 2. Setup the EventChannel to stream updates to Flutter
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TRIM_CHANNEL_NAME
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var eventScope: CoroutineScope? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (events == null) return
                    // Combine both state and progress flows into a single stream
                    eventScope = CoroutineScope(Dispatchers.Main + SupervisorJob())
                    eventScope?.launch {
                        cropAndScale.status.combine(cropAndScale.progress) { status, progress ->
                            mapOf(
                                "status" to status.name,
                                "progress" to progress.progress,
                                "currentFrame" to progress.currentFrame,
                                "totalFrames" to progress.totalFrames
                            )
                        }.collect { update ->
                            events.success(update)
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventScope?.cancel()
                    eventScope = null
                }
            }
        )
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ECODE_CHANNEL_NAME
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var eventScope: CoroutineScope? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (events == null) return

                    eventScope = CoroutineScope(Dispatchers.Main + SupervisorJob())
                    eventScope?.launch {
                        overlayAndEncode.status.combine(overlayAndEncode.progress) { status, progress ->
                            mapOf(
                                "status" to status.name,
                                "progress" to progress.progress,
                                "currentFrame" to progress.currentFrame,
                                "totalFrames" to progress.totalFrames
                            )
                        }.collect { update ->
                            events.success(update)
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventScope?.cancel()
                    eventScope = null
                }
            }
        )
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_WHATSAPP_STICKER_FOLDER) {
            val folderResult = pendingWhatsAppFolderResult ?: return
            pendingWhatsAppFolderResult = null
            val treeUri = data?.data
            if (resultCode != Activity.RESULT_OK || treeUri == null) {
                folderResult.success(null)
                return
            }
            folderResult.success(copyStickerFolder(treeUri))
            return
        }
        if (requestCode != REQUEST_WHATSAPP_STICKERS) return
        val result = pendingWhatsAppStickerResult ?: return
        pendingWhatsAppStickerResult = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            result.success(emptyList<String>())
            return
        }

        val uris = mutableListOf<Uri>()
        val clipData = data.clipData
        if (clipData != null) {
            for (index in 0 until clipData.itemCount) {
                uris.add(clipData.getItemAt(index).uri)
            }
        } else {
            data.data?.let { uris.add(it) }
        }

        val paths = uris.mapNotNull { copyUriToCache(it) }
        result.success(paths)
    }

    private fun copyStickerFolder(treeUri: Uri): Map<String, Any> {
        val treeDocumentId = DocumentsContract.getTreeDocumentId(treeUri)
        var folderName = "WhatsApp import"
        try {
            val documentUri = DocumentsContract.buildDocumentUriUsingTree(
                treeUri,
                treeDocumentId
            )
            contentResolver.query(
                documentUri,
                arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
                null,
                null,
                null
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    folderName =
                        cursor.getString(0)?.takeIf { it.isNotBlank() } ?: folderName
                }
            }
        } catch (_: Exception) {
            // Keep the fallback name.
        }

        val entries = mutableListOf<Pair<String, Uri>>()
        try {
            val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
                treeUri,
                treeDocumentId
            )
            contentResolver.query(
                childrenUri,
                arrayOf(
                    DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                    DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                    DocumentsContract.Document.COLUMN_MIME_TYPE
                ),
                null,
                null,
                null
            )?.use { cursor ->
                while (cursor.moveToNext()) {
                    val documentId = cursor.getString(0) ?: continue
                    val displayName = cursor.getString(1) ?: continue
                    val mimeType = cursor.getString(2) ?: ""
                    if (mimeType == DocumentsContract.Document.MIME_TYPE_DIR) continue
                    if (!displayName.endsWith(".webp", ignoreCase = true)) continue
                    entries.add(
                        displayName to DocumentsContract.buildDocumentUriUsingTree(
                            treeUri,
                            documentId
                        )
                    )
                }
            }
        } catch (_: Exception) {
            return mapOf("name" to folderName, "paths" to emptyList<String>())
        }

        val paths = entries
            .sortedBy { it.first.lowercase() }
            .mapNotNull { (_, uri) -> copyUriToCache(uri) }
        return mapOf("name" to folderName, "paths" to paths)
    }

    private fun copyUriToCache(uri: Uri): String? {
        return try {
            var displayName = "sticker.webp"
            contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME),
                null,
                null,
                null
            )?.use { cursor ->
                val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (index >= 0 && cursor.moveToFirst()) {
                    displayName = cursor.getString(index) ?: displayName
                }
            }
            val safeName = displayName.replace(Regex("[^A-Za-z0-9._-]"), "_")
            val directory = File(cacheDir, "whatsapp_stickers").apply { mkdirs() }
            val destination = File.createTempFile("sticker_", "_$safeName", directory)
            contentResolver.openInputStream(uri)?.use { input ->
                destination.outputStream().use { output ->
                    input.copyTo(output)
                }
            }
            destination.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        pendingWhatsAppStickerResult = null
        cropAndScale.release()
        scope.cancel()
    }
}

