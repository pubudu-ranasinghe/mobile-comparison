package com.example.pocket.kmp

import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        val store = pocketStore(filesDir)
        setContent {
            PocketApp(store) {
                Log.i("Pocket", "POCKET_READY")
                reportFullyDrawn()
            }
        }
    }
}
