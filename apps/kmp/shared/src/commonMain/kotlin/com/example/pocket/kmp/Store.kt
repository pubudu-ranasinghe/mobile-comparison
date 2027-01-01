package com.example.pocket.kmp

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class Store(private val storage: Storage) {
    /** Null until the file has been read. Always sorted newest first. */
    var entries by mutableStateOf<List<Entry>?>(null)
        private set

    private val scope = MainScope()

    // One at a time, so a later write can never be overtaken by an earlier one.
    private val disk = Dispatchers.Default.limitedParallelism(1)

    init {
        scope.launch {
            val loaded = withContext(disk) { runCatching { storage.read()?.let(::decode) }.getOrNull() }
            if (loaded != null) entries = loaded else replace(seed(1_000, now().day))
        }
    }

    fun add(cents: Long, cat: Int) {
        val current = entries ?: return
        val moment = now()
        val id = (current.maxOfOrNull { it.id } ?: 0) + 1
        val entry = Entry(id, cents, cat, "New expense", moment.day, moment.minute)
        replace((current + entry).sortedWith(NewestFirst))
    }

    fun delete(id: Int) {
        replace(entries?.filterNot { it.id == id } ?: return)
    }

    /** The stress test: 1,000 rows <-> 10,000 rows. */
    fun reseed() {
        val current = entries ?: return
        replace(seed(if (current.size > 5_000) 1_000 else 10_000, now().day))
    }

    private fun replace(next: List<Entry>) {
        entries = next
        scope.launch(disk) { runCatching { storage.write(encode(next)) } }
    }
}
