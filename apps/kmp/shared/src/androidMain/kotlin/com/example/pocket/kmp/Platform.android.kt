package com.example.pocket.kmp

import androidx.activity.compose.BackHandler
import androidx.compose.runtime.Composable
import java.io.File
import java.util.Calendar

private var store: Store? = null

/** One store per process, so a recreated activity keeps the loaded data and pending writes. */
fun pocketStore(filesDir: File): Store =
    store ?: Store(AndroidStorage(File(filesDir, "pocket.json"))).also { store = it }

private class AndroidStorage(private val file: File) : Storage {
    override fun read(): String? = if (file.exists()) file.readText() else null

    override fun write(text: String) {
        val temp = File(file.path + ".tmp")
        temp.writeText(text)
        check(temp.renameTo(file)) { "Could not replace ${file.name}" }
    }
}

actual fun now(): Moment {
    val c = Calendar.getInstance()
    val day = daysFromCivil(
        c.get(Calendar.YEAR),
        c.get(Calendar.MONTH) + 1,
        c.get(Calendar.DAY_OF_MONTH),
    )
    return Moment(day, c.get(Calendar.HOUR_OF_DAY) * 60 + c.get(Calendar.MINUTE))
}

@Composable
actual fun SystemBack(enabled: Boolean, onBack: () -> Unit) = BackHandler(enabled, onBack)
