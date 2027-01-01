package com.example.pocket.rn

import android.util.AtomicFile
import android.util.Log
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import java.io.File
import java.util.concurrent.Executors

class NativePocketModule(context: ReactApplicationContext) : NativePocketSpec(context) {
  private val file = AtomicFile(File(context.filesDir, "pocket.json"))
  private val io = Executors.newSingleThreadExecutor()

  override fun read(promise: Promise) {
    io.execute {
      promise.resolve(runCatching { file.readFully().decodeToString() }.getOrNull())
    }
  }

  override fun write(text: String) {
    io.execute {
      val stream = file.startWrite()
      try {
        stream.write(text.encodeToByteArray())
        file.finishWrite(stream)
      } catch (e: Exception) {
        file.failWrite(stream)
        Log.e("Pocket", "Could not save", e)
      }
    }
  }

  override fun ready() {
    val activity = reactApplicationContext.currentActivity ?: return
    activity.runOnUiThread {
      Log.i("Pocket", "POCKET_READY")
      activity.reportFullyDrawn()
    }
  }

  override fun invalidate() {
    io.shutdown()
  }

  companion object {
    const val NAME = NativePocketSpec.NAME
  }
}
