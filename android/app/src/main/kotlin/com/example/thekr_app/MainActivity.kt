package com.example.thekr_app

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Magnetic north to true north, for the Qibla compass.
        DeclinationChannel.attach(flutterEngine.dartExecutor.binaryMessenger)
        // Listening to a muezzin's voice before choosing it for the athan.
        AthanPreviewChannel.attach(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }
}
