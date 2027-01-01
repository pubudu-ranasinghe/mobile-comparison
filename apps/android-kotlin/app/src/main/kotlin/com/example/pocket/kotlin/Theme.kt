package com.example.pocket.kotlin

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.TextUnit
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

private val Light = Palette(
    Color(0xFFF7F6F3), Color(0xFFFFFFFF), Color(0xFF161618), Color(0xFF6E6E76),
    Color(0xFFECEAE5), Color(0xFFD9D6CF), Color(0xFF4F5DFF), Color(0xFFE5484D),
)
private val Dark = Palette(
    Color(0xFF101012), Color(0xFF1C1C1F), Color(0xFFF4F4F5), Color(0xFF9A9AA3),
    Color(0xFF2A2A2F), Color(0xFF3A3A41), Color(0xFF7C86FF), Color(0xFFF2555A),
)

val LocalPalette = staticCompositionLocalOf { Light }

@Composable
fun PocketTheme(content: @Composable () -> Unit) {
    CompositionLocalProvider(LocalPalette provides if (isSystemInDarkTheme()) Dark else Light, content = content)
}

@Composable
fun Label(
    text: String,
    size: TextUnit = 16.sp,
    modifier: Modifier = Modifier,
    color: Color = LocalPalette.current.text,
    weight: FontWeight = FontWeight.Normal,
    align: TextAlign = TextAlign.Start,
    tabular: Boolean = false,
) {
    BasicText(
        text = text,
        modifier = modifier,
        style = TextStyle(
            color = color,
            fontSize = size,
            fontWeight = weight,
            textAlign = align,
            fontFeatureSettings = if (tabular) "tnum" else null,
        ),
        maxLines = 1,
        overflow = TextOverflow.Ellipsis,
    )
}
