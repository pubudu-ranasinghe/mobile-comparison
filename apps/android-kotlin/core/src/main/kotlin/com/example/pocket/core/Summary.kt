package com.example.pocket.core

import java.time.LocalDate
import java.time.temporal.ChronoUnit

sealed interface ListItem {
    data class Day(val date: LocalDate) : ListItem
    data class Row(val entry: Entry) : ListItem
}

/** Everything the screen shows, computed once per change. */
class Summary(
    val today: LocalDate,
    val items: List<ListItem>,
    /** Day totals in cents, oldest (6 days ago) first. */
    val bars: List<Long>,
) {
    val weekTotal: Long = bars.sum()
}

/** [entries] must already be sorted newest first. */
fun summarize(entries: List<Entry>, today: LocalDate): Summary {
    val bars = LongArray(7)
    val items = ArrayList<ListItem>(entries.size + entries.size / 8 + 1)
    var day: LocalDate? = null
    for (entry in entries) {
        if (entry.date != day) {
            day = entry.date
            items.add(ListItem.Day(entry.date))
        }
        items.add(ListItem.Row(entry))
        val age = ChronoUnit.DAYS.between(entry.date, today)
        if (age in 0..6) bars[6 - age.toInt()] += entry.cents
    }
    return Summary(today, items, bars.toList())
}
