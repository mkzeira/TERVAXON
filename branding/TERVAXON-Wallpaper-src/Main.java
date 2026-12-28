package com.tervaxon.wallpaper;
import android.app.Activity;
import android.app.WallpaperManager;
import android.os.Bundle;
import java.io.FileInputStream;
public class Main extends Activity {
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    try {
      WallpaperManager.getInstance(this).setStream(
        new FileInputStream("/sdcard/tervaxon-wallpaper.png"), null, true,
        WallpaperManager.FLAG_SYSTEM | WallpaperManager.FLAG_LOCK);
    } catch (Exception e) { e.printStackTrace(); }
    finish();
  }
}
