package com.tervaxon.updater;

import android.app.Activity;
import android.os.Bundle;
import android.os.RecoverySystem;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import org.json.JSONArray;
import org.json.JSONObject;

public class Main extends Activity {
  private TextView status;
  private Button checkBtn;
  private Button installBtn;
  private File otaFile;

  private static String prop(String key, String def) {
    try {
      Class<?> c = Class.forName("android.os.SystemProperties");
      String v = (String) c.getMethod("get", String.class, String.class).invoke(null, key, def);
      return (v == null || v.isEmpty()) ? def : v;
    } catch (Exception e) {
      return def;
    }
  }

  private static String get(String url) throws Exception {
    HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
    c.setRequestProperty("User-Agent", "TERVAXON-Updater");
    c.setConnectTimeout(15000);
    c.setReadTimeout(30000);
    InputStream in = c.getInputStream();
    java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream();
    byte[] buf = new byte[8192];
    int n;
    while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
    in.close();
    c.disconnect();
    return new String(b.toByteArray(), "UTF-8");
  }

  private static void download(String url, File out) throws Exception {
    HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
    c.setRequestProperty("User-Agent", "TERVAXON-Updater");
    c.setConnectTimeout(15000);
    c.setReadTimeout(120000);
    InputStream in = c.getInputStream();
    FileOutputStream f = new FileOutputStream(out);
    byte[] buf = new byte[65536];
    int n;
    while ((n = in.read(buf)) > 0) f.write(buf, 0, n);
    f.close();
    in.close();
    c.disconnect();
  }

  private static String sha256(File f) throws Exception {
    MessageDigest md = MessageDigest.getInstance("SHA-256");
    InputStream in = new java.io.FileInputStream(f);
    byte[] buf = new byte[65536];
    int n;
    while ((n = in.read(buf)) > 0) md.update(buf, 0, n);
    in.close();
    byte[] d = md.digest();
    StringBuilder s = new StringBuilder();
    for (byte b : d) s.append(String.format("%02x", b));
    return s.toString();
  }

  private void say(final String s) {
    runOnUiThread(new Runnable() { public void run() { status.setText(s); } });
  }

  private void work(final boolean install) {
    checkBtn.setEnabled(false);
    installBtn.setEnabled(false);
    new Thread(new Runnable() {
      public void run() {
        try {
          String api = prop("ro.tervaxon.update.url",
            "https://api.github.com/repos/mkzeira/TERVAXON/releases/latest");
          String cur = prop("ro.tervaxon.version", "1.0");
          say("Consultando " + api + "...");
          JSONObject rel = new JSONObject(get(api));
          String tag = rel.optString("tag_name", "");
          String version = tag.startsWith("v") ? tag.substring(1) : tag;
          JSONArray assets = rel.optJSONArray("assets");
          String otaUrl = null, sumsUrl = null, otaName = null;
          for (int i = 0; assets != null && i < assets.length(); i++) {
            JSONObject a = assets.getJSONObject(i);
            String name = a.optString("name", "");
            if (name.startsWith("TERVAXON-OTA-") && name.endsWith(".zip")) {
              otaUrl = a.optString("browser_download_url");
              otaName = name;
            } else if (name.equals("SHA256SUMS")) {
              sumsUrl = a.optString("browser_download_url");
            }
          }
          if (otaUrl == null) {
            say("Release " + tag + " encontrada, mas sem pacote OTA para TWRP.\nUse o PC: branding\\tervaxon-update.ps1 -Flash");
            return;
          }
          String expected = null;
          if (sumsUrl != null) {
            String sums = get(sumsUrl);
            for (String line : sums.split("\\r?\\n")) {
              String[] p = line.trim().split("\\s+");
              if (p.length >= 2 && p[1].equals(otaName)) expected = p[0].toLowerCase();
            }
          }
          String state = version.equals(cur) ? "Versao atual: " + cur + " (latest: " + tag + ")"
                                             : "Atualizacao disponivel: " + cur + " -> " + tag;
          if (!install) {
            say(state + "\nPacote: " + otaName + "\nSHA-256: " + (expected == null ? "nao informado" : expected)
              + "\n\nToque em 'Baixar e instalar' para atualizar via TWRP.");
            return;
          }
          otaFile = new File(getCacheDir(), otaName);
          say(state + "\nBaixando " + otaName + "...");
          download(otaUrl, otaFile);
          String got = sha256(otaFile);
          if (expected != null && !got.equals(expected)) {
            say("ERRO: SHA-256 nao confere.\nEsperado: " + expected + "\nRecebido: " + got);
            return;
          }
          say("SHA-256 OK (" + got + ")\nAgendando instalacao no recovery (TWRP)...");
          RecoverySystem.installPackage(Main.this, otaFile);
        } catch (Exception e) {
          say("Erro: " + e.getMessage()
            + "\n\nSe nao houver TWRP/custom recovery, atualize pelo PC com branding\\tervaxon-update.ps1 -Flash");
        } finally {
          runOnUiThread(new Runnable() {
            public void run() { checkBtn.setEnabled(true); installBtn.setEnabled(true); }
          });
        }
      }
    }).start();
  }

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    status = new TextView(this);
    status.setTextSize(16);
    status.setPadding(32, 32, 32, 24);
    status.setText("TERVAXON Updater " + prop("ro.tervaxon.version", "1.0")
      + "\nRepo: " + prop("ro.tervaxon.update.repo", "mkzeira/TERVAXON")
      + "\n\nToque em 'Verificar atualizacao'.");
    checkBtn = new Button(this);
    checkBtn.setText("Verificar atualizacao");
    checkBtn.setOnClickListener(new View.OnClickListener() {
      public void onClick(View v) { work(false); }
    });
    installBtn = new Button(this);
    installBtn.setText("Baixar e instalar (TWRP)");
    installBtn.setOnClickListener(new View.OnClickListener() {
      public void onClick(View v) { work(true); }
    });
    android.widget.LinearLayout root = new android.widget.LinearLayout(this);
    root.setOrientation(android.widget.LinearLayout.VERTICAL);
    root.setBackgroundColor(0xFF080A0E);
    root.addView(status);
    root.addView(checkBtn);
    root.addView(installBtn);
    setContentView(root);
  }
}
