package com.AndroidQuartz.church_admin

import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.util.GeneratedPluginRegister

class MainActivity: FlutterFragmentActivity() {
    override fun createFlutterFragment(): FlutterFragment {
        val defaultFragment = super.createFlutterFragment()

        return ScreenshotBlockingFlutterFragment().apply { arguments = defaultFragment.arguments }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegister.registerGeneratedPlugins(flutterEngine)
    }
}
