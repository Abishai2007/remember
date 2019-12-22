package me.remem.app;

import android.os.Bundle;

import com.facebook.stetho.Stetho;

import io.flutter.app.FlutterActivity;
import io.flutter.plugins.GeneratedPluginRegistrant;

public class MainActivity extends FlutterActivity {
  @Override
  protected void onCreate(Bundle savedInstanceState) {
    super.onCreate(savedInstanceState);
    Stetho.initializeWithDefaults(this);
    GeneratedPluginRegistrant.registerWith(this);
  }
}
