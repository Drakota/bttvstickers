package com.drakota.bttvstickers

import android.content.ClipDescription
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.inputmethodservice.InputMethodService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.GridView
import android.widget.ImageButton
import androidx.core.content.FileProvider
import androidx.core.view.inputmethod.InputConnectionCompat
import androidx.core.view.inputmethod.InputContentInfoCompat
import com.bumptech.glide.Glide
import com.bumptech.glide.request.FutureTarget
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.Future


class StickerInputMethod : InputMethodService() {
    private val PACK_PATH_PATTERN = "%s/app_flutter/pack.json"
    private val PORTRAIT_COLUMNS = 4
    private val LANDSCAPE_COLUMNS = 8
    private val TAG = "StickerInputMethod"

    private class PendingSend(val download: FutureTarget<File>, val task: Future<*>)

    private val mainHandler = Handler(Looper.getMainLooper())

    // A single thread keeps pack loads and sends in the order they were asked for.
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()

    // Only touched on the main thread.
    private val pendingSends = mutableListOf<PendingSend>()
    private var session = 0

    private var emoteList: GridView? = null
    private var packAdapter: PackAdapter? = null
    private var packReader: PackReader? = null

    private fun commitImage(emote: JSONObject, file: File) {
        val inputConnection = currentInputConnection ?: return
        val editorInfo = currentInputEditorInfo ?: return
        val contentUri = FileProvider.getUriForFile(
            applicationContext,
            applicationContext.packageName + ".fileProvider",
            file
        )
        val mimeType = "image/" + emote.getString("imageType")
        val inputContentInfo = InputContentInfoCompat(
                contentUri,
                ClipDescription(emote.getString("code"), arrayOf(mimeType)),
                null
        )
        var flags = 0
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N_MR1) {
            flags = flags or InputConnectionCompat.INPUT_CONTENT_GRANT_READ_URI_PERMISSION
        } else {
            grantUriPermission(
                editorInfo.packageName,
                contentUri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION
            )
        }
        InputConnectionCompat.commitContent(inputConnection, editorInfo, inputContentInfo, flags, null)
    }

    private fun commitContent(emote: JSONObject) {
        val cacheDir = applicationContext.externalCacheDir
        if (cacheDir == null) {
            Log.w(TAG, "No cache directory to send the sticker from")
            return
        }
        val imageType = emote.getString("imageType")
        val sendSession = session
        val download = Glide
                .with(applicationContext)
                .downloadOnly()
                .load(emote.getString("imageUrl"))
                .submit()

        val task = worker.submit {
            val result = runCatching {
                val cacheFile = StickerCache(cacheDir).newFile(imageType)
                download.get().copyTo(cacheFile, true)
                cacheFile
            }
            mainHandler.post {
                pendingSends.removeAll { it.download === download }
                Glide.with(applicationContext).clear(download)
                // The editor may have changed while the sticker downloaded.
                if (sendSession != session) return@post
                result
                    .onSuccess { commitImage(emote, it) }
                    .onFailure { Log.w(TAG, "Couldn't send the sticker", it) }
            }
        }
        pendingSends.add(PendingSend(download, task))
    }

    private fun cancelPendingSends() {
        session++
        for (send in pendingSends) {
            send.task.cancel(true)
            Glide.with(applicationContext).clear(send.download)
        }
        pendingSends.clear()
    }

    private fun loadPack() {
        val reader = packReader ?: return
        val adapter = packAdapter ?: return
        worker.execute {
            try {
                val emotes = reader.readIfChanged() ?: return@execute
                mainHandler.post { adapter.updateEmotes(emotes) }
            } catch (e: IOException) {
                Log.w(TAG, "Couldn't read the pack", e)
            } catch (e: JSONException) {
                Log.w(TAG, "Couldn't parse the pack", e)
            }
        }
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        emoteList?.numColumns =
            if (resources.configuration.orientation == Configuration.ORIENTATION_PORTRAIT) PORTRAIT_COLUMNS
            else LANDSCAPE_COLUMNS
        loadPack()
    }

    override fun onCreateInputView(): View {
        val imeManager: InputMethodManager = applicationContext.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        val root: View = layoutInflater.inflate(R.layout.keyboard, null)

        val keyboardSwitchBtn: ImageButton = root.findViewById(R.id.KeyboardSwitchBtn)
        keyboardSwitchBtn.setOnClickListener {
            imeManager.showInputMethodPicker()
        }

        val adapter = PackAdapter(applicationContext, JSONArray(), this::commitContent)
        val list: GridView = root.findViewById(R.id.EmoteList)
        list.adapter = adapter
        emoteList = list
        packAdapter = adapter
        // A fresh reader, so the new view gets filled even if pack.json didn't change.
        packReader = PackReader(File(String.format(PACK_PATH_PATTERN, applicationInfo.dataDir)))
        return root
    }

    override fun onFinishInput() {
        cancelPendingSends()
        super.onFinishInput()
    }

    override fun onDestroy() {
        cancelPendingSends()
        worker.shutdownNow()
        mainHandler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}
