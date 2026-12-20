package com.example.zerohunger

import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.MediaStore
import androidx.core.content.IntentCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
        // image_picker passes the temporary capture URI in EXTRA_OUTPUT.
        // Grant the camera access explicitly instead of relying on Android's implicit grant.
        if (intent.action == MediaStore.ACTION_IMAGE_CAPTURE && intent.clipData == null) {
            val output = IntentCompat.getParcelableExtra(intent, MediaStore.EXTRA_OUTPUT, Uri::class.java)
            if (output?.scheme == "content" && output.authority == "$packageName.flutter.image_provider") {
                intent.clipData = ClipData.newRawUri("photo", output)
                intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            }
        }
        super.startActivityForResult(intent, requestCode, options)
    }
}
