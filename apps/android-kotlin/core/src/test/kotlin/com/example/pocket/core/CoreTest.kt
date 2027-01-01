package com.example.pocket.core

import java.time.LocalDate
import kotlin.test.Test
import kotlin.test.assertEquals

class CoreTest {
    private val today = LocalDate.of(2027, 1, 1)

    @Test
    fun seedMatchesTheSpec() {
        val entries = seed(SmallSeed, today)
        val summary = summarize(entries, today)
        assertEquals(1590, entries.first().cents)
        assertEquals(5, entries.first().cat)
        assertEquals(206332, summary.weekTotal)
        assertEquals(34359, summary.bars.last())
        assertEquals(listOf<Long>(23385, 36022, 31904, 26429, 29774, 24459, 34359), summary.bars)
        assertEquals(2512248, entries.sumOf { it.cents })
        assertEquals(25456973, seed(StressSeed, today).sumOf { it.cents })
    }

    @Test
    fun jsonRoundTrips() {
        val entries = seed(100, today)
        assertEquals(entries, decode(encode(entries)))
    }

    @Test
    fun formatting() {
        assertEquals("$0.00", money(0))
        assertEquals("$2,063.32", money(206332))
        assertEquals("$99,999.99", money(MaxCents))
        assertEquals("08:15", clock(495))
        assertEquals("Today", dayTitle(today, today))
        assertEquals("Mon 28 Dec", dayTitle(LocalDate.of(2026, 12, 28), today))
    }

    @Test
    fun keypad() {
        assertEquals(125, listOf("1", "2", "5").fold(0L, ::press))
        assertEquals(12, press(125, "⌫"))
        assertEquals(500, press(5, "00"))
        assertEquals(MaxCents, press(MaxCents, "1"))
    }
}
