package com.example.pocket.core

import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

/** "$1,234.56" whatever the locale. */
fun money(cents: Long): String {
    val whole = (cents / 100).toString()
    val grouped = StringBuilder()
    for ((i, c) in whole.withIndex()) {
        if (i > 0 && (whole.length - i) % 3 == 0) grouped.append(',')
        grouped.append(c)
    }
    return "$$grouped.${twoDigits((cents % 100).toInt())}"
}

private fun twoDigits(n: Int) = if (n < 10) "0$n" else "$n"

fun clock(minute: Int): String = "${twoDigits(minute / 60)}:${twoDigits(minute % 60)}"

private val dayFormat = DateTimeFormatter.ofPattern("EEE d MMM", Locale.ENGLISH)

fun dayTitle(date: LocalDate, today: LocalDate): String = when (date) {
    today -> "Today"
    today.minusDays(1) -> "Yesterday"
    else -> dayFormat.format(date)
}

const val MaxCents = 9_999_999L

/** Keypad input: digits shift in as cents. Keys past the maximum are ignored. */
fun press(cents: Long, key: String): Long {
    if (key == "⌫") return cents / 10
    var next = cents
    for (digit in key) next = next * 10 + digit.digitToInt()
    return if (next > MaxCents) cents else next
}
