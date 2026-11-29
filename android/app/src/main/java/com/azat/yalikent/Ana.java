package com.azat.yalikent;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.ServiceWorkerClient;
import android.webkit.ServiceWorkerController;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

/*
 * YALIKENT kabuğu: oyun APK'nın içindeki kopyadan, sitenin adresiyle açılır (three.js ve yazı tipleri internetten gelir).
 * Yatay, tam ekran, ekran açık kalır. Sayfaya window.YKAndroid köprüsü verilir:
 *   kanal() → "kok" ya da "test" (test kanalında oyun üstte TEST bandı gösterir),
 *   guncelle() → Uygulama Merkezi'nde bu uygulamanın sayfası (güncelleme yalnızca oradan; bkz. Magaza).
 * Geri tuşu oyunun menüsünü açıp kapatır (Esc gibi).
 */
public class Ana extends Activity {
    private static final String EV = "azataslan065-png.github.io", YOL = BuildConfig.YOL;
    private static final String ADRES = "https://" + EV + YOL + "index.html";
    private WebView w;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (Build.VERSION.SDK_INT >= 28) getWindow().getAttributes().layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
        w = new WebView(this);
        w.setBackgroundColor(Color.parseColor("#080a12"));
        setContentView(w);
        tamEkran();
        WebSettings s = w.getSettings();
        Yakinlastirma.kur(w);   // iki parmakla yakınlaştırma kapalı (bkz. Yakinlastirma)
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setAllowFileAccess(false);
        s.setTextZoom(100);
        s.setSupportZoom(false);
        s.setBuiltInZoomControls(false);
        s.setDisplayZoomControls(false);
        s.setUserAgentString(s.getUserAgentString() + " YalikentApp/" + BuildConfig.VERSION_CODE);
        w.setOverScrollMode(View.OVER_SCROLL_NEVER);
        w.setVerticalScrollBarEnabled(false);
        w.setHorizontalScrollBarEnabled(false);
        if (Build.VERSION.SDK_INT >= 26) w.setRendererPriorityPolicy(WebView.RENDERER_PRIORITY_IMPORTANT, false);
        w.addJavascriptInterface(new Kopru(), "YKAndroid");
        w.setWebViewClient(new WebViewClient() {
            @Override public void onPageCommitVisible(WebView v, String u) { super.onPageCommitVisible(v, u); Yakinlastirma.engelle(v); }
            @Override public void onPageFinished(WebView v, String u) { super.onPageFinished(v, u); Yakinlastirma.engelle(v); }
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                if (!r.isForMainFrame()) return false;
                Uri u = r.getUrl(); String p = u.getPath();
                if (EV.equals(u.getHost()) && p != null && p.startsWith(YOL)) return false;
                try { startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (Exception ignored) { }
                return true;
            }
            @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) { return ver(r); }
        });
        // Sayfanın service worker'ı da APK'daki kopyayı alsın (sitedeki eski sürüm araya girmesin)
        if (Build.VERSION.SDK_INT >= 24) {
            try { ServiceWorkerController.getInstance().setServiceWorkerClient(new ServiceWorkerClient() {
                @Override public WebResourceResponse shouldInterceptRequest(WebResourceRequest r) { return ver(r); }
            }); } catch (Exception ignored) { }
        }
        w.loadUrl(ADRES);
        Magaza.denetle(this);   // güncelleme varsa Uygulama Merkezi'ne yönlendirir (bkz. Magaza)
    }

    final class Kopru {
        @JavascriptInterface public String kanal() { return BuildConfig.KANAL; }
        @JavascriptInterface public void guncelle() { runOnUiThread(() -> Magaza.ac(Ana.this)); }
    }

    private WebResourceResponse ver(WebResourceRequest r) {
        try {
            Uri u = r.getUrl();
            if (!"GET".equalsIgnoreCase(r.getMethod())) return null;
            String kutuphane = kutuphane(u);
            if (kutuphane != null) {   // oyun motoru APK'nın içinden: internet olmadan da açılır
                Map<String, String> hd = new HashMap<>(); hd.put("Access-Control-Allow-Origin", "*");
                return new WebResourceResponse("text/javascript", "utf-8", 200, "OK", hd, getAssets().open("lib/" + kutuphane));
            }
            if (!EV.equals(u.getHost())) return null;
            String p = u.getPath();
            if (p == null || !p.startsWith(YOL)) return null;
            String ad = p.substring(YOL.length());
            if (ad.isEmpty()) ad = "index.html";
            if (ad.contains("..") || ad.startsWith("/")) return null;
            if (ad.equals("service-worker.js")) {   // APK'da önbellek gerekmez: boş service worker
                Map<String, String> hd = new HashMap<>(); hd.put("Cache-Control", "no-store");
                return new WebResourceResponse("text/javascript", "utf-8", 200, "OK", hd, new java.io.ByteArrayInputStream(new byte[0]));
            }
            String tur = ad.endsWith(".html") ? "text/html" : ad.endsWith(".json") ? "application/json" : ad.endsWith(".png") ? "image/png" : null;
            if (tur == null) return null;
            InputStream in = getAssets().open(ad);
            Map<String, String> hd = new HashMap<>();
            hd.put("Cache-Control", "no-store");
            return new WebResourceResponse(tur, tur.startsWith("image/") ? null : "utf-8", 200, "OK", hd, in);
        } catch (Exception e) { return null; }
    }

    /* three.js (cdnjs, r128) ve Yuka (jsdelivr, 0.7.8) istekleri APK'daki kopyaya yönlendirilir. */
    private String kutuphane(Uri u) {
        String h = u.getHost(), p = u.getPath();
        if (h == null || p == null) return null;
        if (h.equals("cdnjs.cloudflare.com") && p.endsWith("/three.js/r128/three.min.js")) return "three.min.js";
        if (h.equals("cdn.jsdelivr.net") && p.startsWith("/npm/yuka@0.7.8/") && p.endsWith("yuka.min.js")) return "yuka.min.js";
        return null;
    }

    @SuppressWarnings("deprecation")
    private void tamEkran() {
        w.setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE);
    }

    @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) tamEkran(); }

    /* Geri tuşu: oyunun menüsü (Esc). */
    @Override public void onBackPressed() {
        w.evaluateJavascript("(function(){var o={key:'Escape',code:'Escape',keyCode:27,which:27,bubbles:true};"
            + "window.dispatchEvent(new KeyboardEvent('keydown',o));setTimeout(function(){window.dispatchEvent(new KeyboardEvent('keyup',o));},60);})()", null);
    }

    @Override protected void onPause() { super.onPause(); w.onPause(); }
    @Override protected void onResume() { super.onResume(); w.onResume(); tamEkran(); Magaza.denetle(this); }
    @Override protected void onDestroy() { if (w != null) w.destroy(); super.onDestroy(); }
}
