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
import android.view.ContextThemeWrapper
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.ImageButton
import androidx.core.content.FileProvider
import androidx.core.view.inputmethod.EditorInfoCompat
import androidx.core.view.inputmethod.InputConnectionCompat
import androidx.core.view.inputmethod.InputContentInfoCompat
import com.bumptech.glide.Glide
import com.bumptech.glide.request.FutureTarget
import com.drakota.bttvstickers.whatsapp.WhatsAppSticker
import com.drakota.bttvstickers.whatsapp.WhatsAppStickerCache
import org.json.JSONException
import java.io.File
import java.io.IOException
import java.util.concurrent.CancellationException
import java.util.concurrent.ExecutionException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.Future


class StickerInputMethod : InputMethodService() {
    private val PACK_PATH_PATTERN = "%s/app_flutter/pack.json"
    private val SETTINGS_PATH_PATTERN = "%s/app_flutter/settings.json"
    private val WHATSAPP_STICKERS_DIR = "whatsapp_stickers"
    private val TAG = "StickerInputMethod"

    // Most sends are quicker than this, and a spinner would only flash.
    private val SLOW_SEND_MS = 300L

    private class Sticker(val file: File, val mimeType: String)

    private class PendingSend(val imageUrl: String, val download: FutureTarget<File>, val task: Future<*>) {
        var isSlow = false
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    // A single thread keeps pack loads and sends in the order they were asked for.
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()

    // Only touched on the main thread.
    private val pendingSends = mutableListOf<PendingSend>()
    private var session = 0
    private var packs = emptyList<Pack>()
    private val lastPack by lazy { LastPack(this) }
    private val recentEmotes by lazy { RecentEmotes(this) }

    private var emoteList: EmoteGridView? = null
    private var emptyPack: EmptyPackView? = null
    private var recentButton: View? = null
    private var packChips: PackChipsView? = null
    private var packAdapter: PackAdapter? = null
    private var packReader: PackReader? = null
    private var viewLook: KeyboardLook? = null

    private fun mimeTypeOf(emote: Emote) = "image/" + emote.imageType

    private fun sendEmote(emote: Emote) {
        val editorInfo = currentInputEditorInfo ?: return
        if (acceptsMimeType(EditorInfoCompat.getContentMimeTypes(editorInfo), mimeTypeOf(emote))) {
            commitContent(emote)
        } else {
            commitName(emote)
        }
    }

    private fun commitName(emote: Emote) {
        val inputConnection = currentInputConnection ?: return
        val textBefore = inputConnection.getTextBeforeCursor(1, 0)
        inputConnection.commitText(emoteText(emote.code, textBefore), 1)
        recentEmotes.add(emote)
    }

    private fun commitImage(emote: Emote, sticker: Sticker) {
        val inputConnection = currentInputConnection ?: return
        val editorInfo = currentInputEditorInfo ?: return
        val contentUri = FileProvider.getUriForFile(
            applicationContext,
            applicationContext.packageName + ".fileProvider",
            sticker.file
        )
        val inputContentInfo = InputContentInfoCompat(
                contentUri,
                ClipDescription(emote.code, arrayOf(sticker.mimeType)),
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
        val sent = InputConnectionCompat.commitContent(inputConnection, editorInfo, inputContentInfo, flags, null)
        if (sent) {
            recentEmotes.add(emote)
        } else {
            // Some fields declare image types but still refuse the image.
            if (sticker.mimeType == WhatsAppSticker.MIME_TYPE) {
                reportHandledError(
                    IllegalStateException("The field refused the sticker"),
                    "while sending a WhatsApp sticker",
                    emote.imageUrl,
                )
                commitContent(emote, allowWhatsAppSticker = false)
            } else {
                commitName(emote)
            }
        }
    }

    private fun whatsAppSticker(emote: Emote, gif: () -> File, cacheDir: File): Sticker? =
        WhatsAppStickerCache(File(cacheDir, WHATSAPP_STICKERS_DIR))
            .getOrCreate(
                emote.imageUrl,
                onFailure = {
                    // A failed or cancelled download says nothing about the conversion.
                    if (it !is ExecutionException && it !is CancellationException) {
                        reportHandledError(it, "while making a WhatsApp sticker", emote.imageUrl)
                    }
                },
            ) { WhatsAppSticker(applicationContext).fromGif(gif()) }
            ?.let { Sticker(it, WhatsAppSticker.MIME_TYPE) }

    private fun commitContent(emote: Emote, allowWhatsAppSticker: Boolean = true) {
        val editorInfo = currentInputEditorInfo ?: return
        val cacheDir = applicationContext.externalCacheDir
        if (cacheDir == null) {
            Log.w(TAG, "No cache directory to send the sticker from")
            return
        }
        val forWhatsApp = allowWhatsAppSticker &&
            WhatsAppSticker.isWanted(EditorInfoCompat.getContentMimeTypes(editorInfo), emote.imageType)
        val sendSession = session
        val download = Glide
                .with(applicationContext)
                .downloadOnly()
                .load(emote.imageUrl)
                .submit()

        val task = worker.submit {
            val result = runCatching {
                val converted = if (forWhatsApp) whatsAppSticker(emote, download::get, cacheDir) else null
                converted ?: Sticker(
                    download.get().copyTo(StickerCache(cacheDir).newFile(emote.imageType), true),
                    mimeTypeOf(emote),
                )
            }
            mainHandler.post {
                pendingSends.removeAll { it.download === download }
                showSlowSends()
                Glide.with(applicationContext).clear(download)
                // The editor may have changed while the sticker downloaded.
                if (sendSession != session) return@post
                result
                    .onSuccess { commitImage(emote, it) }
                    .onFailure { Log.w(TAG, "Couldn't send the sticker", it) }
            }
        }
        val send = PendingSend(emote.imageUrl, download, task)
        pendingSends.add(send)
        mainHandler.postDelayed({
            send.isSlow = true
            showSlowSends()
        }, SLOW_SEND_MS)
    }

    private fun showSlowSends() {
        packAdapter?.updateSending(pendingSends.filter { it.isSlow }.map { it.imageUrl }.toSet())
    }

    private fun cancelPendingSends() {
        session++
        for (send in pendingSends) {
            send.task.cancel(true)
            Glide.with(applicationContext).clear(send.download)
        }
        pendingSends.clear()
        showSlowSends()
    }

    private fun loadPack() {
        val reader = packReader ?: return
        val adapter = packAdapter ?: return
        worker.execute {
            try {
                val packs = reader.readIfChanged() ?: return@execute
                mainHandler.post { showPacks(adapter, packs) }
            } catch (e: IOException) {
                Log.w(TAG, "Couldn't read the pack", e)
            } catch (e: JSONException) {
                Log.w(TAG, "Couldn't parse the pack", e)
            }
        }
    }

    private fun showPacks(adapter: PackAdapter, packs: List<Pack>) {
        // The view may have been replaced while the packs were read.
        if (adapter !== packAdapter) return
        this.packs = packs
        showPack(packToShow(packs + recentPack(packs, recentEmotes.imageUrls), lastPack.id))
    }

    private fun openPack(pack: Pack) {
        lastPack.id = pack.id
        showPack(pack)
        // Each pack starts at the top
        emoteList?.setSelection(0)
    }

    private fun openRecent() = openPack(recentPack(packs, recentEmotes.imageUrls))

    private fun showPack(pack: Pack) {
        val isRecent = pack.id == RECENT_ID
        recentButton?.isSelected = isRecent
        packChips?.show(packs, pack)
        packAdapter?.updateEmotes(pack.emotes)
        val isEmpty = pack.emotes.isEmpty()
        emptyPack?.setHint(if (isRecent) R.string.empty_recent_hint else R.string.empty_pack_hint)
        emoteList?.visibility = if (isEmpty) View.GONE else View.VISIBLE
        emptyPack?.visibility = if (isEmpty) View.VISIBLE else View.GONE
    }

    // settings.json is a few bytes, and reading it before the view is built avoids
    // showing the keyboard in the wrong colors first.
    private fun wantedLook(): KeyboardLook {
        val systemIsDark = (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        return KeyboardLook.read(File(String.format(SETTINGS_PATH_PATTERN, applicationInfo.dataDir)), systemIsDark)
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
        // The settings may have been changed in the app since the view was built.
        if (wantedLook() != viewLook) setInputView(onCreateInputView())
        // Only when the keyboard opens, so the emotes don't move while someone taps them.
        if (!restarting && lastPack.id == RECENT_ID && packs.isNotEmpty()) openRecent()
        loadPack()
    }

    override fun onCreateInputView(): View {
        val imeManager: InputMethodManager = applicationContext.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
        val look = wantedLook()
        val context = themedContext(look.isDark)
        val root: View = LayoutInflater.from(context).inflate(R.layout.keyboard, null)
        root.padForSystemBars()

        val switchButton = root.findViewById<ImageButton>(R.id.KeyboardSwitchBtn)
        switchButton.setOnClickListener { imeManager.showInputMethodPicker() }
        // Android 13 and later offer their own switch keyboard button next to the keyboard.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) switchButton.visibility = View.GONE
        root.findViewById<ImageButton>(R.id.EditPackBtn).setOnClickListener { openApp() }
        root.findViewById<ImageButton>(R.id.BackspaceBtn).setOnClickListener { backspace() }

        val adapter = PackAdapter(context, emptyList(), look.pauseAnimations, this::sendEmote)
        val list: EmoteGridView = root.findViewById(R.id.EmoteList)
        list.adapter = adapter
        emoteList = list
        emptyPack = root.findViewById(R.id.EmptyPack)
        packChips = root.findViewById<PackChipsView>(R.id.PackChips).also { it.onPackSelected = this::openPack }
        recentButton = root.findViewById<View>(R.id.RecentBtn).also { button ->
            button.setOnClickListener { openRecent() }
        }
        packAdapter = adapter
        showSlowSends()
        viewLook = look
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
