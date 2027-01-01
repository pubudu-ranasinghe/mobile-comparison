package com.example.pocket.kmp

import androidx.compose.animation.core.spring
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

class Palette(
    val background: Color,
    val surface: Color,
    val text: Color,
    val secondary: Color,
    val chip: Color,
    val barIdle: Color,
    val accent: Color,
    val danger: Color,
)

val Light = Palette(
    Color(0xFFF7F6F3), Color(0xFFFFFFFF), Color(0xFF161618), Color(0xFF6E6E76),
    Color(0xFFECEAE5), Color(0xFFD9D6CF), Color(0xFF4F5DFF), Color(0xFFE5484D),
)
val Dark = Palette(
    Color(0xFF101012), Color(0xFF1C1C1F), Color(0xFFF4F4F5), Color(0xFF9A9AA3),
    Color(0xFF2A2A2F), Color(0xFF3A3A41), Color(0xFF7C86FF), Color(0xFFF2555A),
)

/** The one spring used everywhere (mass 1). */
fun <T> pocketSpring(visibilityThreshold: T? = null) =
    spring(dampingRatio = 0.8f, stiffness = 300f, visibilityThreshold = visibilityThreshold)

fun style(size: Int, color: Color, weight: FontWeight = FontWeight.Normal) =
    TextStyle(fontSize = size.sp, color = color, fontWeight = weight)
