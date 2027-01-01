package com.example.pocket.kmp

import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

private const val MaxCents = 9_999_999L
private val Keys = listOf(listOf("1", "2", "3"), listOf("4", "5", "6"), listOf("7", "8", "9"), listOf("00", "0", "⌫"))

private fun press(cents: Long, key: String): Long {
    val next = when (key) {
        "⌫" -> cents / 10
        "00" -> cents * 100
        else -> cents * 10 + key.toLong()
    }
    return if (next > MaxCents) cents else next
}

@Composable
fun AddSheet(
    open: Boolean,
    palette: Palette,
    bottomInset: Dp,
    onClose: () -> Unit,
    onSave: (cents: Long, cat: Int) -> Unit,
) {
    val progress = remember { Animatable(0f) }
    LaunchedEffect(open) { progress.animateTo(if (open) 1f else 0f, pocketSpring(0.001f)) }
    val visible by remember { derivedStateOf { progress.value > 0f } }
    SystemBack(open, onClose)
    if (!open && !visible) return

    var cents by rememberSaveable { mutableStateOf(0L) }
    var cat by rememberSaveable { mutableStateOf(0) }
    // A reopened sheet starts empty, even if it was reopened while still sliding away.
    LaunchedEffect(open) {
        if (open && progress.value == 0f) {
            cents = 0
            cat = 0
        }
    }

    Box(Modifier.fillMaxSize()) {
        Box(
            Modifier
                .fillMaxSize()
                .graphicsLayer { alpha = progress.value.coerceIn(0f, 1f) }
                .background(Color.Black.copy(alpha = 0.4f))
                .clickable(interactionSource = null, indication = null, onClick = onClose),
        )
        Column(
            Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .graphicsLayer { translationY = (1f - progress.value) * size.height }
                // Fills the gap under the sheet when the spring overshoots.
                .drawBehind {
                    drawRect(palette.surface, topLeft = Offset(0f, size.height), size = size)
                }
                .clip(RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp))
                .background(palette.surface)
                .pointerInput(Unit) {} // taps on the sheet must not reach the scrim
                .padding(20.dp)
                .padding(bottom = bottomInset),
        ) {
            BasicText(
                formatMoney(cents),
                Modifier.fillMaxWidth(),
                style(48, palette.text, FontWeight.Bold).copy(textAlign = TextAlign.Center, fontFeatureSettings = "tnum"),
            )
            Spacer(Modifier.height(16.dp))
            Categories.indices.chunked(3).forEachIndexed { row, indices ->
                if (row > 0) Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    for (i in indices) {
                        val selected = i == cat
                        Box(
                            Modifier
                                .weight(1f)
                                .height(40.dp)
                                .clip(CircleShape)
                                .background(if (selected) Color(Categories[i].color) else palette.chip)
                                .clickable(interactionSource = null, indication = null) { cat = i },
                            contentAlignment = Alignment.Center,
                        ) {
                            BasicText(Categories[i].name, style = style(15, if (selected) Color.White else palette.text))
                        }
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            for (row in Keys) {
                Row {
                    for (key in row) {
                        Key(key, palette, Modifier.weight(1f)) { cents = press(cents, key) }
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            Box(
                Modifier
                    .fillMaxWidth()
                    .height(52.dp)
                    .alpha(if (cents > 0) 1f else 0.4f)
                    .clip(RoundedCornerShape(16.dp))
                    .background(palette.accent)
                    .clickable(enabled = open && cents > 0) { onSave(cents, cat) },
                contentAlignment = Alignment.Center,
            ) {
                BasicText("Save", style = style(17, Color.White, FontWeight.SemiBold))
            }
        }
    }
}

@Composable
private fun Key(label: String, palette: Palette, modifier: Modifier, onClick: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    Box(
        modifier
            .height(56.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(if (pressed) palette.chip else Color.Transparent)
            .clickable(interaction, indication = null, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        BasicText(label, style = style(24, palette.text, FontWeight.Medium))
    }
}
