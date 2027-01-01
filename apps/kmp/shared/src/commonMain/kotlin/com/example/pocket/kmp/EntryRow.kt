package com.example.pocket.kmp

import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch

@Composable
fun EntryRow(entry: Entry, palette: Palette, modifier: Modifier, onDelete: () -> Unit) {
    val category = Categories[entry.cat]
    val offset = remember(entry.id) { Animatable(0f) }
    var drag by remember(entry.id) { mutableStateOf(0f) }
    val delete by rememberUpdatedState(onDelete)
    val scope = rememberCoroutineScope()

    Box(
        modifier
            .fillMaxWidth()
            .height(64.dp)
            .pointerInput(entry.id) {
                detectHorizontalDragGestures(
                    onDragStart = { drag = offset.value },
                    onDragEnd = {
                        scope.launch {
                            if (-drag > size.width * 0.4f) {
                                offset.animateTo(-size.width.toFloat(), pocketSpring(1f))
                                delete()
                            } else {
                                offset.animateTo(0f, pocketSpring(1f))
                            }
                        }
                    },
                    onDragCancel = { scope.launch { offset.animateTo(0f, pocketSpring(1f)) } },
                ) { change, amount ->
                    change.consume()
                    drag = (drag + amount).coerceIn(-size.width.toFloat(), 0f)
                    scope.launch { offset.snapTo(drag) }
                }
            },
    ) {
        // Only composed while swiped, so resting rows pay nothing for it.
        if (offset.value < 0f) {
            Box(Modifier.fillMaxSize().background(palette.danger), contentAlignment = Alignment.CenterEnd) {
                BasicText("Delete", Modifier.padding(end = 20.dp), style(16, Color.White, FontWeight.SemiBold))
            }
        }
        Row(
            Modifier
                .fillMaxSize()
                .graphicsLayer { translationX = offset.value }
                .background(palette.background)
                .padding(horizontal = 20.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                Modifier.size(40.dp).background(Color(category.color), CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(category.name.take(1), style = style(17, Color.White, FontWeight.Bold))
            }
            Column(Modifier.weight(1f).padding(horizontal = 12.dp)) {
                BasicText(entry.note, style = style(16, palette.text), maxLines = 1, overflow = TextOverflow.Ellipsis)
                BasicText(
                    "${category.name} · ${formatTime(entry.minute)}",
                    style = style(13, palette.secondary),
                    maxLines = 1,
                )
            }
            BasicText(
                formatMoney(entry.cents),
                style = style(16, palette.text, FontWeight.SemiBold).copy(fontFeatureSettings = "tnum"),
            )
        }
    }
}
