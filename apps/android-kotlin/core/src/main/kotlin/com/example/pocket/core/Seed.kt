package com.example.pocket.core

import java.time.LocalDate

const val SmallSeed = 1_000
const val StressSeed = 10_000

/** 32-bit xorshift, so every build generates the same data. */
private class XorShift(private var x: UInt = 2027u) {
    fun next(): UInt {
        x = x xor (x shl 13)
        x = x xor (x shr 17)
        x = x xor (x shl 5)
        return x
    }

    fun below(n: Int): Int = (next() % n.toUInt()).toInt()
}

fun seed(count: Int, today: LocalDate): List<Entry> {
    val random = XorShift()
    return List(count) { i ->
        val cat = random.below(Categories.size)
        val cents = 100L + random.below(4900)
        val note = Categories[cat].notes[random.below(3)]
        Entry(i + 1L, cents, cat, note, today.minusDays(i / 12L), 1320 - (i % 12) * 75)
    }.sortedWith(NewestFirst)
}
