package com.example.pocket.kotlin

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.pocket.core.Categories
import com.example.pocket.core.money
import com.example.pocket.core.press

private val Keys = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "00", "0", "⌫")

@Composable
fun AddSheet(open: Boolean, onClose: () -> Unit, onSave: (cents: Long, cat: Int) -> Unit) {
    BackHandler(enabled = open, onBack = onClose)

    AnimatedVisibility(open, enter = fadeIn(pocketSpring()), exit = fadeOut(pocketSpring())) {
        Box(
            Modifier.fillMaxSize()
                .background(Color.Black.copy(alpha = 0.4f))
                .clickable(interactionSource = null, indication = null, onClick = onClose),
        )
    }
    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.BottomCenter) {
        AnimatedVisibility(
            open,
            enter = slideInVertically(pocketSpring(IntOffset(1, 1))) { it },
            exit = slideOutVertically(pocketSpring(IntOffset(1, 1))) { it },
        ) {
            SheetContent(onSave)
        }
    }
}

@Composable
private fun SheetContent(onSave: (Long, Int) -> Unit) {
    val palette = LocalPalette.current
    // Fresh each time the sheet opens, because the content leaves composition when closed.
    var cents by remember { mutableLongStateOf(0L) }
    var cat by remember { mutableIntStateOf(0) }

    Column(
        Modifier.fillMaxWidth()
            .background(palette.surface, RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp))
            // Stops taps on the sheet from reaching the scrim behind it.
            .pointerInput(Unit) {}
            .windowInsetsPadding(WindowInsets.safeDrawing.only(WindowInsetsSides.Bottom + WindowInsetsSides.Horizontal))
            .padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        Label(
            money(cents), 48.sp, Modifier.fillMaxWidth(),
            weight = FontWeight.Bold, align = TextAlign.Center, tabular = true,
        )
        for (row in Categories.indices.chunked(3)) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                for (i in row) {
                    val category = Categories[i]
                    val selected = i == cat
                    Box(
                        Modifier.weight(1f).height(40.dp)
                            .background(if (selected) Color(category.color) else palette.chip, CircleShape)
                            .clickable(interactionSource = null, indication = null) { cat = i },
                        contentAlignment = Alignment.Center,
                    ) {
                        Label(category.name, 14.sp, color = if (selected) Color.White else palette.text)
                    }
                }
            }
        }
        Column {
            for (row in Keys.chunked(3)) {
                Row {
                    for (key in row) Key(key, Modifier.weight(1f)) { cents = press(cents, key) }
                }
            }
        }
        Spacer(Modifier.height(0.dp))
        Box(
            Modifier.fillMaxWidth().height(52.dp)
                .alpha(if (cents > 0) 1f else 0.4f)
                .background(palette.accent, RoundedCornerShape(16.dp))
                .clickable(enabled = cents > 0) { onSave(cents, cat) },
            contentAlignment = Alignment.Center,
        ) {
            Label("Save", 16.sp, color = Color.White, weight = FontWeight.SemiBold)
        }
    }
}

@Composable
private fun Key(key: String, modifier: Modifier, onClick: () -> Unit) {
    val palette = LocalPalette.current
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    Box(
        modifier.height(56.dp)
            .background(if (pressed) palette.chip else Color.Transparent, RoundedCornerShape(16.dp))
            .clickable(interaction, indication = null, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Label(key, 24.sp, weight = FontWeight.Medium)
    }
}
