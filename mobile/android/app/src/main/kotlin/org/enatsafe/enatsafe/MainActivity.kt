package org.enatsafe.enatsafe

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Block screenshots and blur app preview in Android recents switcher.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
