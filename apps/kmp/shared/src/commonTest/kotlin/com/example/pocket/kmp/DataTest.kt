package com.example.pocket.kmp

import kotlin.test.Test
import kotlin.test.assertEquals

class DataTest {
    private val today = daysFromCivil(2027, 1, 1)

    @Test
    fun seedMatchesTheSpec() {
        val entries = seed(1_000, today)
        assertEquals(1590L, entries.first().cents)
        assertEquals(5, entries.first().cat)
        val bars = (6 downTo 0).map { ago -> entries.filter { it.day == today - ago }.sumOf { it.cents } }
        assertEquals(listOf(23385L, 36022L, 31904L, 26429L, 29774L, 24459L, 34359L), bars)
        assertEquals("$2,063.32", formatMoney(bars.sum()))
        assertEquals(2512248L, entries.sumOf { it.cents })
        assertEquals(25456973L, seed(10_000, today).sumOf { it.cents })
    }

    @Test
    fun fileRoundTrips() {
        val entries = seed(50, today)
        assertEquals(entries, decode(encode(entries)))
    }

    @Test
    fun dates() {
        assertEquals("Mon 28 Dec", dayTitle(today - 4, today))
        assertEquals("Yesterday", dayTitle(today - 1, today))
        assertEquals(CivilDate(2028, 2, 29), civilFromDays(daysFromCivil(2028, 2, 29)))
    }
}
