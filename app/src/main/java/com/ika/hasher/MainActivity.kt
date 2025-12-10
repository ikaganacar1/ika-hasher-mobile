package com.ika.hasher

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Bundle
import android.widget.Button
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import java.security.MessageDigest

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        val hashButton = findViewById<Button>(R.id.hashButton)
        val hashResultText = findViewById<TextView>(R.id.hashResultText)

        hashButton.setOnClickListener {
            val hash = hashString("ika")
            hashResultText.text = hash
            copyToClipboard(hash)
            Toast.makeText(this, "Hash copied to clipboard!", Toast.LENGTH_SHORT).show()
        }
    }

    private fun hashString(input: String): String {
        val bytes = MessageDigest.getInstance("SHA-256").digest(input.toByteArray())
        return bytes.joinToString("") { "%02x".format(it) }
    }

    private fun copyToClipboard(text: String) {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val clip = ClipData.newPlainText("ika hash", text)
        clipboard.setPrimaryClip(clip)
    }
}
