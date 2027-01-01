package com.example.pocket.kotlin

import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.ReportDrawnWhen
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels

class MainActivity : ComponentActivity() {
    private val store by viewModels<Store>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        fullyDrawnReporter.addOnReportDrawnListener { Log.i("POCKET_READY", "list drawn") }
        setContent {
            ReportDrawnWhen { store.summary != null }
            PocketTheme { PocketScreen(store) }
        }
    }

    override fun onResume() {
        super.onResume()
        store.refresh()
    }
}
