package com.example.pocket.kmp

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animate
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.State
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch
import kotlin.math.max
import kotlin.math.roundToLong

private sealed class ListItem(val key: Any) {
    class Header(val day: Int) : ListItem("day$day")
    class Row(val entry: Entry) : ListItem(entry.id)
}

private class Model(val items: List<ListItem>, val today: Int, val bars: List<Long>) {
    val total = bars.sum()
}

private fun model(entries: List<Entry>): Model {
    val today = now().day
    val bars = LongArray(7)
    val items = ArrayList<ListItem>(entries.size + entries.size / 8)
    var day: Int? = null
    for (entry in entries) {
        if (entry.day != day) {
            day = entry.day
            items += ListItem.Header(entry.day)
        }
        items += ListItem.Row(entry)
        val ago = today - entry.day
        if (ago in 0..6) bars[6 - ago] += entry.cents
    }
    return Model(items, today, bars.toList())
}

@Composable
fun PocketApp(store: Store, onReady: () -> Unit) {
    val palette = if (isSystemInDarkTheme()) Dark else Light
    val entries = store.entries
    Box(Modifier.fillMaxSize().background(palette.background)) {
        if (entries != null) {
            Screen(store, remember(entries) { model(entries) }, palette)
            LaunchedEffect(Unit) {
                // The second frame callback runs after the first frame with the list was drawn.
                withFrameNanos {}
                withFrameNanos {}
                onReady()
            }
        }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun Screen(store: Store, model: Model, palette: Palette) {
    var sheetOpen by rememberSaveable { mutableStateOf(false) }
    val listState = rememberLazyListState()
    val scope = rememberCoroutineScope()

    // Held here, not in the header, so scrolling the header away does not restart them.
    val bars = remember { List(7) { Animatable(0f) } }
    val largest = max(model.bars.max(), 1L)
    LaunchedEffect(model.bars) {
        model.bars.forEachIndexed { i, cents ->
            val height = max(cents.toFloat() / largest * 96f, 4f)
            launch { bars[i].animateTo(height, pocketSpring(0.1f)) }
        }
    }
    val total = remember { mutableStateOf(model.total) }
    LaunchedEffect(model.total) {
        val from = total.value
        val change = model.total - from
        if (change != 0L) {
            animate(0f, 1f, animationSpec = pocketSpring(0.0001f)) { progress, _ ->
                total.value = from + (change * progress.toDouble()).roundToLong()
            }
            total.value = model.total
        }
    }

    val safe = WindowInsets.safeDrawing.asPaddingValues()
    val top = safe.calculateTopPadding()
    val bottom = safe.calculateBottomPadding()

    LazyColumn(
        state = listState,
        modifier = Modifier.fillMaxSize(),
        contentPadding = PaddingValues(top = top, bottom = bottom + 96.dp),
    ) {
        item(key = "header") { Header(model, bars, total, palette, store::reseed) }
        items(
            items = model.items,
            key = { it.key },
            contentType = { it is ListItem.Header },
        ) { item ->
            val motion = Modifier.animateItem(
                fadeInSpec = pocketSpring(),
                placementSpec = pocketSpring(IntOffset(1, 1)),
                fadeOutSpec = pocketSpring(),
            )
            when (item) {
                is ListItem.Header -> BasicText(
                    dayTitle(item.day, model.today),
                    motion.padding(start = 20.dp, end = 20.dp, top = 24.dp, bottom = 8.dp),
                    style(13, palette.secondary, FontWeight.SemiBold),
                )

                is ListItem.Row -> EntryRow(item.entry, palette, motion) { store.delete(item.entry.id) }
            }
        }
    }

    // Keeps scrolled rows from running under the status bar.
    Box(Modifier.fillMaxWidth().height(top).background(palette.background))

    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(if (pressed) 0.92f else 1f, pocketSpring(0.001f))
    Box(Modifier.fillMaxSize().padding(safe.horizontal()).padding(end = 20.dp, bottom = bottom + 20.dp)) {
        Box(
            Modifier
                .align(Alignment.BottomEnd)
                .size(56.dp)
                .graphicsLayer {
                    scaleX = scale
                    scaleY = scale
                }
                .clip(CircleShape)
                .background(palette.accent)
                .clickable(interaction, indication = null) { sheetOpen = true },
            contentAlignment = Alignment.Center,
        ) {
            Canvas(Modifier.size(20.dp)) {
                val thickness = 2.5.dp.toPx()
                drawRect(Color.White, Offset(0f, (size.height - thickness) / 2), Size(size.width, thickness))
                drawRect(Color.White, Offset((size.width - thickness) / 2, 0f), Size(thickness, size.height))
            }
        }
    }

    AddSheet(
        open = sheetOpen,
        palette = palette,
        bottomInset = bottom,
        onClose = { sheetOpen = false },
        onSave = { cents, cat ->
            store.add(cents, cat)
            sheetOpen = false
            scope.launch { listState.scrollToItem(0) }
        },
    )
}

private fun PaddingValues.horizontal() = PaddingValues(
    start = calculateLeftPadding(LayoutDirection.Ltr),
    end = calculateRightPadding(LayoutDirection.Ltr),
)

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun Header(
    model: Model,
    bars: List<Animatable<Float, *>>,
    total: State<Long>,
    palette: Palette,
    onReseed: () -> Unit,
) {
    Column(Modifier.fillMaxWidth().padding(horizontal = 20.dp)) {
        Spacer(Modifier.height(16.dp))
        BasicText(
            "Pocket",
            Modifier.combinedClickable(
                interactionSource = null,
                indication = null,
                onLongClick = onReseed,
                onClick = {},
            ),
            style(28, palette.text, FontWeight.Bold),
        )
        Spacer(Modifier.height(16.dp))
        BasicText("Last 7 days", style = style(13, palette.secondary))
        Total(total, palette)
        Spacer(Modifier.height(16.dp))
        Canvas(Modifier.fillMaxWidth().height(96.dp)) {
            val gap = 8.dp.toPx()
            val width = (size.width - gap * 6) / 7
            bars.forEachIndexed { i, bar ->
                val height = bar.value.dp.toPx()
                drawRoundRect(
                    color = if (i == 6) palette.accent else palette.barIdle,
                    topLeft = Offset(i * (width + gap), size.height - height),
                    size = Size(width, height),
                    cornerRadius = CornerRadius(minOf(6.dp.toPx(), height / 2)),
                )
            }
        }
        Spacer(Modifier.height(6.dp))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            for (i in 0..6) {
                BasicText(
                    weekdayInitial(model.today - 6 + i),
                    Modifier.weight(1f),
                    style(11, palette.secondary).copy(textAlign = TextAlign.Center),
                )
            }
        }
    }
}

// Its own composable so the counting animation recomposes only this text.
@Composable
private fun Total(total: State<Long>, palette: Palette) {
    BasicText(formatMoney(total.value), style = style(40, palette.text, FontWeight.Bold))
}
