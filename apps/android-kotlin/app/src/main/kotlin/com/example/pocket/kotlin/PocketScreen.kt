package com.example.pocket.kotlin

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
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
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.pocket.core.Categories
import com.example.pocket.core.Entry
import com.example.pocket.core.ListItem
import com.example.pocket.core.Summary
import com.example.pocket.core.clock
import com.example.pocket.core.dayTitle
import com.example.pocket.core.money
import kotlin.math.roundToInt
import kotlin.math.roundToLong
import kotlinx.coroutines.launch

/** The one spring used everywhere. */
fun <T> pocketSpring(threshold: T? = null) =
    spring<T>(dampingRatio = 0.8f, stiffness = 300f, visibilityThreshold = threshold)

@Composable
fun PocketScreen(store: Store) {
    val palette = LocalPalette.current
    var sheetOpen by rememberSaveable { mutableStateOf(false) }
    val list = rememberLazyListState()
    val scope = rememberCoroutineScope()

    Box(Modifier.fillMaxSize().background(palette.background)) {
        store.summary?.let { summary ->
            // Held here, not in the header item, so scrolling away and back doesn't replay them.
            val bars = remember { List(7) { Animatable(0f) } }
            val total = remember { Animatable(summary.weekTotal.toFloat()) }
            LaunchedEffect(summary) {
                val max = summary.bars.max().coerceAtLeast(1)
                summary.bars.forEachIndexed { i, cents ->
                    launch { bars[i].animateTo((cents * 96f / max).coerceAtLeast(4f), pocketSpring()) }
                }
                total.animateTo(summary.weekTotal.toFloat(), pocketSpring(1f))
            }

            val insets = WindowInsets.safeDrawing.asPaddingValues()
            val direction = LocalLayoutDirection.current
            LazyColumn(
                state = list,
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    start = 20.dp + insets.calculateLeftPadding(direction),
                    end = 20.dp + insets.calculateRightPadding(direction),
                    top = 16.dp + insets.calculateTopPadding(),
                    bottom = 96.dp + insets.calculateBottomPadding(),
                ),
            ) {
                item(key = "header", contentType = "header") {
                    Header(
                        summary = summary,
                        total = {
                            if (total.isRunning) total.value.roundToLong() else summary.weekTotal
                        },
                        bars = bars,
                        onLongPressTitle = store::toggleStress,
                    )
                }
                items(
                    items = summary.items,
                    key = { if (it is ListItem.Row) it.entry.id else (it as ListItem.Day).date.toString() },
                    contentType = { it::class },
                ) { item ->
                    val animated = Modifier.animateItem(
                        fadeInSpec = pocketSpring(),
                        placementSpec = pocketSpring(IntOffset(1, 1)),
                        fadeOutSpec = pocketSpring(),
                    )
                    when (item) {
                        is ListItem.Day -> Label(
                            dayTitle(item.date, summary.today), 13.sp,
                            animated.padding(top = 24.dp, bottom = 8.dp),
                            color = palette.secondary, weight = FontWeight.SemiBold,
                        )
                        is ListItem.Row -> SwipeRow(item.entry, animated) { store.delete(item.entry.id) }
                    }
                }
            }
        }

        AddButton(Modifier.align(Alignment.BottomEnd).safeDrawingPadding().padding(20.dp)) { sheetOpen = true }

        AddSheet(
            open = sheetOpen,
            onClose = { sheetOpen = false },
            onSave = { cents, cat ->
                sheetOpen = false
                store.add(cents, cat)
                scope.launch { list.scrollToItem(0) }
            },
        )
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun Header(
    summary: Summary,
    total: () -> Long,
    bars: List<Animatable<Float, *>>,
    onLongPressTitle: () -> Unit,
) {
    val palette = LocalPalette.current
    Column(Modifier.fillMaxWidth()) {
        Label(
            "Pocket", 28.sp,
            Modifier.combinedClickable(
                interactionSource = null,
                indication = null,
                onLongClick = onLongPressTitle,
                onClick = {},
            ),
            weight = FontWeight.Bold,
        )
        Spacer(Modifier.height(16.dp))
        Label("Last 7 days", 13.sp, color = palette.secondary)
        Total(total)
        Spacer(Modifier.height(16.dp))
        Canvas(Modifier.fillMaxWidth().height(96.dp)) {
            val gap = 8.dp.toPx()
            val width = (size.width - gap * 6) / 7
            bars.forEachIndexed { i, bar ->
                val height = bar.value.dp.toPx().coerceAtLeast(0f)
                drawRoundRect(
                    color = if (i == 6) palette.accent else palette.barIdle,
                    topLeft = Offset(i * (width + gap), size.height - height),
                    size = Size(width, height),
                    cornerRadius = CornerRadius(6.dp.toPx()),
                )
            }
        }
        Spacer(Modifier.height(4.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            for (age in 6 downTo 0) {
                Label(
                    summary.today.minusDays(age.toLong()).dayOfWeek.name.take(1), 11.sp,
                    Modifier.weight(1f), color = palette.secondary, align = TextAlign.Center,
                )
            }
        }
    }
}

/** Reads the animated value in its own scope so only this text recomposes. */
@Composable
private fun Total(total: () -> Long) {
    Label(money(total()), 40.sp, weight = FontWeight.Bold, tabular = true)
}

@Composable
private fun SwipeRow(entry: Entry, modifier: Modifier, onDelete: () -> Unit) {
    val palette = LocalPalette.current
    val scope = rememberCoroutineScope()
    val offset = remember { Animatable(0f) }
    var width by remember { mutableStateOf(0) }
    var dragged by remember { mutableStateOf(0f) }

    Box(
        modifier.fillMaxWidth().height(64.dp)
            .onSizeChanged { width = it.width }
            .draggable(
                orientation = Orientation.Horizontal,
                state = rememberDraggableState { delta ->
                    dragged = (dragged + delta).coerceIn(-width.toFloat(), 0f)
                    scope.launch { offset.snapTo(dragged) }
                },
                onDragStarted = { dragged = offset.value },
                onDragStopped = {
                    if (-dragged > width * 0.4f) {
                        offset.animateTo(-width.toFloat(), pocketSpring(1f))
                        onDelete()
                    } else {
                        offset.animateTo(0f, pocketSpring(1f))
                    }
                },
            ),
    ) {
        // Drawn only while swiping.
        Box(
            Modifier.fillMaxSize()
                .graphicsLayer { alpha = if (offset.value < 0f) 1f else 0f }
                .background(palette.danger),
            contentAlignment = Alignment.CenterEnd,
        ) {
            Label("Delete", 16.sp, Modifier.padding(end = 20.dp), color = Color.White, weight = FontWeight.SemiBold)
        }
        RowContent(
            entry,
            Modifier.offset { IntOffset(offset.value.roundToInt(), 0) }.background(palette.background),
        )
    }
}

@Composable
private fun RowContent(entry: Entry, modifier: Modifier) {
    val palette = LocalPalette.current
    val category = Categories[entry.cat]
    Row(modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically) {
        Box(
            Modifier.size(40.dp).background(Color(category.color), CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Label(category.name.take(1), 17.sp, color = Color.White, weight = FontWeight.Bold)
        }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Label(entry.note)
            Label("${category.name} · ${clock(entry.minute)}", 13.sp, color = palette.secondary)
        }
        Spacer(Modifier.width(12.dp))
        Label(money(entry.cents), weight = FontWeight.SemiBold, tabular = true)
    }
}

@Composable
private fun AddButton(modifier: Modifier, onClick: () -> Unit) {
    val palette = LocalPalette.current
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(if (pressed) 0.92f else 1f, pocketSpring(0.001f), label = "add")
    Box(
        modifier.size(56.dp)
            .graphicsLayer { scaleX = scale; scaleY = scale }
            .background(palette.accent, CircleShape)
            .clickable(interaction, indication = null, onClickLabel = "Add expense", onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Label("+", 32.sp, color = Color.White)
    }
}
