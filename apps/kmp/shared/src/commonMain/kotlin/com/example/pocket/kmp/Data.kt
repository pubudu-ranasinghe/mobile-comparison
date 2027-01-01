package com.example.pocket.kmp

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

data class Entry(
    val id: Int,
    val cents: Long,
    val cat: Int,
    val note: String,
    val day: Int,
    val minute: Int,
)

class Category(val name: String, val color: Long, val notes: List<String>)

val Categories = listOf(
    Category("Food", 0xFFE8833A, listOf("Lunch", "Groceries", "Coffee")),
    Category("Transport", 0xFF3B82C4, listOf("Train ticket", "Fuel", "Taxi")),
    Category("Shopping", 0xFFB45BC9, listOf("Clothes", "Books", "Gift")),
    Category("Home", 0xFF2F9E6E, listOf("Supplies", "Electricity", "Internet")),
    Category("Fun", 0xFFD9507A, listOf("Cinema", "Concert", "Games")),
    Category("Health", 0xFF1F9EA8, listOf("Pharmacy", "Gym", "Dentist")),
)

val NewestFirst: Comparator<Entry> =
    compareByDescending<Entry> { it.day }.thenByDescending { it.minute }.thenByDescending { it.id }

/** The seed data from the shared spec: 32-bit unsigned xorshift starting at 2027. */
fun seed(count: Int, today: Int): List<Entry> {
    var x = 2027u
    fun next(): UInt {
        x = x xor (x shl 13)
        x = x xor (x shr 17)
        x = x xor (x shl 5)
        return x
    }
    return List(count) { i ->
        val cat = (next() % 6u).toInt()
        val cents = (100u + next() % 4900u).toLong()
        val note = Categories[cat].notes[(next() % 3u).toInt()]
        Entry(i + 1, cents, cat, note, today - i / 12, 1320 - (i % 12) * 75)
    }.sortedWith(NewestFirst)
}

// Days since 1970-01-01 <-> calendar date (Howard Hinnant's algorithms).
fun daysFromCivil(year: Int, month: Int, day: Int): Int {
    val y = if (month <= 2) year - 1 else year
    val era = y.floorDiv(400)
    val yoe = y - era * 400
    val doy = (153 * (if (month > 2) month - 3 else month + 9) + 2) / 5 + day - 1
    val doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468
}

data class CivilDate(val year: Int, val month: Int, val day: Int)

fun civilFromDays(days: Int): CivilDate {
    val z = days + 719468
    val era = z.floorDiv(146097)
    val doe = z - era * 146097
    val yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
    val doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    val mp = (5 * doy + 2) / 153
    val day = doy - (153 * mp + 2) / 5 + 1
    val month = if (mp < 10) mp + 3 else mp - 9
    return CivilDate(yoe + era * 400 + if (month <= 2) 1 else 0, month, day)
}

/** 0 is Monday. */
fun weekday(days: Int): Int = (days + 3).mod(7)

private val WeekdayNames = listOf("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
private val MonthNames =
    listOf("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

fun weekdayInitial(days: Int): String = WeekdayNames[weekday(days)].take(1)

fun dayTitle(day: Int, today: Int): String = when (day) {
    today -> "Today"
    today - 1 -> "Yesterday"
    else -> civilFromDays(day).let { "${WeekdayNames[weekday(day)]} ${it.day} ${MonthNames[it.month - 1]}" }
}

private fun Int.pad(length: Int) = toString().padStart(length, '0')

fun formatTime(minute: Int): String = "${(minute / 60).pad(2)}:${(minute % 60).pad(2)}"

fun formatMoney(cents: Long): String {
    val dollars = (cents / 100).toString()
    val grouped = dollars.reversed().chunked(3).joinToString(",").reversed()
    return "$$grouped.${(cents % 100).toInt().pad(2)}"
}

@Serializable
private data class StoredEntry(
    val id: Int,
    val cents: Long,
    val cat: Int,
    val note: String,
    val date: String,
    val minute: Int,
)

@Serializable
private data class StoredFile(val version: Int, val entries: List<StoredEntry>)

fun encode(entries: List<Entry>): String = Json.encodeToString(
    StoredFile(
        1,
        entries.map {
            val d = civilFromDays(it.day)
            StoredEntry(it.id, it.cents, it.cat, it.note, "${d.year.pad(4)}-${d.month.pad(2)}-${d.day.pad(2)}", it.minute)
        },
    ),
)

/** Throws if the text is not a readable Pocket file. */
fun decode(text: String): List<Entry> {
    val file = Json.decodeFromString<StoredFile>(text)
    require(file.version == 1)
    return file.entries.map {
        require(it.cat in Categories.indices)
        val (y, m, d) = it.date.split("-").map(String::toInt)
        Entry(it.id, it.cents, it.cat, it.note, daysFromCivil(y, m, d), it.minute)
    }.sortedWith(NewestFirst)
}
