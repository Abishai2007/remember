package me.remem.app

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.util.Log

class ShareDispatcherActivity : Activity() {
    companion object {
        private const val TAG = "ShareDispatcherActivity"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        Log.d(TAG, "Received share intent: action=${intent.action}, type=${intent.type}")
        
        // Create intent for MainActivity with proper flags to ensure it launches in our app's task
        val mainIntent = Intent(this, MainActivity::class.java).apply {
            // Copy the original intent data
            action = intent.action
            type = intent.type
            
            // Copy all extras from the original intent
            val originalExtras = intent.extras
            if (originalExtras != null) {
                putExtras(originalExtras)
            }
            
            // Add flags to force MainActivity into our app's task
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            addFlags(Intent.FLAG_ACTIVITY_CLEAR_TASK)
            
            Log.d(TAG, "Forwarding to MainActivity with flags: NEW_TASK | CLEAR_TASK")
        }
        
        try {
            startActivity(mainIntent)
            Log.d(TAG, "Successfully launched MainActivity")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to launch MainActivity", e)
        } finally {
            // Always finish this dispatcher activity
            finish()
        }
    }
}