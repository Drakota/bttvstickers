package com.drakota.bttvstickers

import android.content.ClipDescription
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.inputmethodservice.InputMethodService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.ContextThemeWrapper
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.ImageButton
import android.widget.TextView
import androidx.core.content.FileProvider
import androidx.core.view.inputmethod.EditorInfoCompat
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
    private val SETTINGS_PATH_PATTERN = "%s/app_flutter/settings.json"
    private val TAG = "StickerInputMethod"
    private val GIF = "gif"

    private class Sticker(val file: File, val mimeType: String, val status: String)
    private class PendingSend(val download: FutureTarget<File>, val task: Future<*>)

    private val mainHandler = Handler(Looper.getMainLooper())

    // A single thread keeps pack loads and sends in the order they were asked for.
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()

    // Only touched on the main thread.
    private val pendingSends = mutableListOf<PendingSend>()
    private var session = 0

    private var emoteList: View? = null
    private var emptyPack: View? = null
    private var stickerStatus: TextView? = null
    private var packAdapter: PackAdapter? = null
    private var packReader: PackReader? = null
    private var viewIsDark: Boolean? = null

    private fun commitImage(emote: JSONObject, sticker: Sticker) {
        val inputConnection = currentInputConnection ?: return
        val editorInfo = currentInputEditorInfo ?: return
        val contentUri = FileProvider.getUriForFile(
            applicationContext,
            applicationContext.packageName + ".fileProvider",
            sticker.file
        )
        val inputContentInfo = InputContentInfoCompat(
                contentUri,
                ClipDescription(emote.getString("code"), arrayOf(sticker.mimeType)),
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
        val accepted = InputConnectionCompat.commitContent(inputConnection, editorInfo, inputContentInfo, flags, null)
        stickerStatus?.text = "${sticker.status}\n${if (accepted) "accepted" else "refused"} by the app"
    }

    private fun prepareSticker(download: File, cache: StickerCache, imageType: String, asWhatsAppSticker: Boolean): Sticker {
        var status = "Sent as ${imageType.uppercase()}"
        if (asWhatsAppSticker) {
            try {
                val startedAt = SystemClock.elapsedRealtime()
                val sticker = WhatsAppSticker(applicationContext).fromGif(download)
                if (sticker != null) {
                    val file = cache.newFile("webp")
                    file.writeBytes(sticker.webp)
                    val seconds = (SystemClock.elapsedRealtime() - startedAt) / 1000f
                    status = "Sent as sticker: %d KB, %d/%d frames, q%d, %.1fs".format(
                        sticker.webp.size / 1000, sticker.frames, sticker.gifFrames, sticker.quality, seconds
                    )
                    return Sticker(file, WhatsAppSticker.MIME_TYPE, status)
                }
                status += " (not animated)"
            } catch (e: IOException) {
                Log.w(TAG, "Couldn't make a WhatsApp sticker", e)
                status += " (${e.message})"
            }
        } else if (imageType == GIF) {
            status += " (no sticker support here)"
        }
        val file = cache.newFile(imageType)
        download.copyTo(file, true)
        return Sticker(file, "image/$imageType", status)
    }

    private fun commitContent(emote: JSONObject) {
        val cacheDir = applicationContext.externalCacheDir
        if (cacheDir == null) {
            Log.w(TAG, "No cache directory to send the sticker from")
            return
        }
        val imageType = emote.getString("imageType")
        val editorMimeTypes = currentInputEditorInfo?.let { EditorInfoCompat.getContentMimeTypes(it) }.orEmpty()
        val asWhatsAppSticker = imageType == GIF && WhatsAppSticker.MIME_TYPE in editorMimeTypes
        if (asWhatsAppSticker) stickerStatus?.text = "Making the sticker…"
        val sendSession = session
        val download = Glide
                .with(applicationContext)
                .downloadOnly()
                .load(emote.getString("imageUrl"))
                .submit()

        val task = worker.submit {
            val result = runCatching {
                prepareSticker(download.get(), StickerCache(cacheDir), imageType, asWhatsAppSticker)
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
                mainHandler.post { showEmotes(adapter, emotes) }
            } catch (e: IOException) {
                Log.w(TAG, "Couldn't read the pack", e)
            } catch (e: JSONException) {
                Log.w(TAG, "Couldn't parse the pack", e)
            }
        }
    }

    private fun showEmotes(adapter: PackAdapter, emotes: JSONArray) {
        // The view may have been replaced while the pack was read.
        if (adapter !== packAdapter) return
        adapter.updateEmotes(emotes)
        val isEmpty = emotes.length() == 0
        emoteList?.visibility = if (isEmpty) View.GONE else View.VISIBLE
        emptyPack?.visibility = if (isEmpty) View.VISIBLE else View.GONE
    }

    // settings.json is a few bytes, and reading it before the view is built avoids
    // showing the keyboard in the wrong colors first.
    private fun wantsDark(): Boolean {
        val theme = ThemeSetting.read(File(String.format(SETTINGS_PATH_PATTERN, applicationInfo.dataDir)))
        val systemIsDark = (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        return theme.isDark(systemIsDark)
    }

    private fun themedContext(dark: Boolean): Context {
        val override = Configuration()
        override.uiMode = (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or
            (if (dark) Configuration.UI_MODE_NIGHT_YES else Configuration.UI_MODE_NIGHT_NO)
        return ContextThemeWrapper(this, theme).apply { applyOverrideConfiguration(override) }
    }

    private fun openApp() {
        val intent = packageManager.getLaunchIntentForPackage(packageName) ?: return
        // Started from a service, so it needs a task of its own.
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    // A key event rather than deleteSurroundingText, so a selection or a whole emoji gets deleted.
    private fun backspace() {
        if (currentInputConnection == null) return
        sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL)
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        // The theme may have been changed in the app since the view was built.
        if (wantsDark() != viewIsDark) setInputView(onCreateInputView())
        loadPack()
    }

    override fun onCreateInputView(): View {
        val imeManager: InputMethodManager = applicationContext.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        val dark = wantsDark()
        val context = themedContext(dark)
        val root: View = LayoutInflater.from(context).inflate(R.layout.keyboard, null)
        root.padForSystemBars()

        val switchButton = root.findViewById<ImageButton>(R.id.KeyboardSwitchBtn)
        switchButton.setOnClickListener { imeManager.showInputMethodPicker() }
        // Android 13 and later offer their own switch keyboard button next to the keyboard.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) switchButton.visibility = View.GONE
        root.findViewById<ImageButton>(R.id.EditPackBtn).setOnClickListener { openApp() }
        root.findViewById<ImageButton>(R.id.BackspaceBtn).setOnClickListener { backspace() }

        val adapter = PackAdapter(context, JSONArray(), this::commitContent)
        val list: EmoteGridView = root.findViewById(R.id.EmoteList)
        list.adapter = adapter
        emoteList = list
        emptyPack = root.findViewById(R.id.EmptyPack)
        stickerStatus = root.findViewById(R.id.StickerStatus)
        packAdapter = adapter
        viewIsDark = dark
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
