package com.AndroidQuartz.church_admin

import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.android.FlutterSurfaceView

class ScreenshotBlockingFlutterFragment: FlutterFragment() {
    override fun onFlutterSurfaceViewCreated(flutterSurfaceView: FlutterSurfaceView) {
        super.onFlutterSurfaceViewCreated(flutterSurfaceView)
        // PostHog blacks out replay frames when the window has FLAG_SECURE.
        flutterSurfaceView.setSecure(true)
    }
}
