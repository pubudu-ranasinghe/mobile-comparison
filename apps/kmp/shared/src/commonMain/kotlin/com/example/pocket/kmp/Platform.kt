package com.example.pocket.kmp

import androidx.compose.runtime.Composable

/** The app's private file. Both calls run off the main thread. */
interface Storage {
    fun read(): String?
    fun write(text: String)
}

/** Local date as days since 1970-01-01, and minutes after midnight. */
data class Moment(val day: Int, val minute: Int)

expect fun now(): Moment

@Composable
expect fun SystemBack(enabled: Boolean, onBack: () -> Unit)
