package com.example.pocket.kotlin

import android.app.Application
import android.util.AtomicFile
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.pocket.core.Entry
import com.example.pocket.core.NewestFirst
import com.example.pocket.core.SmallSeed
import com.example.pocket.core.StressSeed
import com.example.pocket.core.Summary
import com.example.pocket.core.decode
import com.example.pocket.core.encode
import com.example.pocket.core.seed
import com.example.pocket.core.summarize
import java.io.File
import java.time.LocalDate
import java.time.LocalTime
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

class Store(app: Application) : AndroidViewModel(app) {
    private val file = AtomicFile(File(app.filesDir, "pocket.json"))
    private var entries: List<Entry> = emptyList()
    private val lock = Mutex()

    /** Null until the file has been read. */
    var summary by mutableStateOf<Summary?>(null)
        private set

    init {
        change(save = false) {
            runCatching { decode(file.readFully().decodeToString()) }
                .getOrElse { seed(SmallSeed, LocalDate.now()).also(::write) }
        }
    }

    fun add(cents: Long, cat: Int) = change {
        val now = LocalTime.now()
        val id = (entries.maxOfOrNull { it.id } ?: 0) + 1
        val entry = Entry(id, cents, cat, "New expense", LocalDate.now(), now.hour * 60 + now.minute)
        (entries + entry).sortedWith(NewestFirst)
    }

    fun delete(id: Long) = change { entries.filterNot { it.id == id } }

    fun toggleStress() = change {
        seed(if (entries.size > SmallSeed * 2) SmallSeed else StressSeed, LocalDate.now())
    }

    /** Moves "Today" along if the date changed while the app was in the background. */
    fun refresh() {
        if (summary != null && summary?.today != LocalDate.now()) change(save = false) { entries }
    }

    /** Changes run one at a time, in order, off the main thread. */
    private fun change(save: Boolean = true, block: () -> List<Entry>) {
        viewModelScope.launch {
            lock.withLock {
                val next = withContext(Dispatchers.Default) {
                    entries = block()
                    summarize(entries, LocalDate.now())
                }
                summary = next
                if (save) withContext(Dispatchers.IO) { write(entries) }
            }
        }
    }

    private fun write(list: List<Entry>) {
        val stream = file.startWrite()
        try {
            stream.write(encode(list).encodeToByteArray())
            file.finishWrite(stream)
        } catch (e: java.io.IOException) {
            file.failWrite(stream)
        }
    }
}
