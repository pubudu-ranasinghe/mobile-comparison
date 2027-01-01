package com.example.pocket.core

import java.time.LocalDate

data class Entry(
    val id: Long,
    val cents: Long,
    val cat: Int,
    val note: String,
    val date: LocalDate,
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
    compareByDescending<Entry> { it.date }.thenByDescending { it.minute }.thenByDescending { it.id }
