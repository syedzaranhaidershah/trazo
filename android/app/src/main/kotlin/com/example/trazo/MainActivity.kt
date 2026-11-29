package com.example.trazo

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Hide app preview in Recent Apps and prevent screenshots of financial data.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
