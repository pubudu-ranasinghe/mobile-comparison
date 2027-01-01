package com.example.pocket.blood;

import android.app.Activity;
import android.content.res.Configuration;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.Window;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.LocalTime;
import org.bloodlang.ui.BloodView;

/** Hosts Blood's view and tells it what only Java knows: storage path, local time and theme. */
public final class MainActivity extends Activity {
    static { System.loadLibrary("pocket"); }

    private BloodView view;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        view = new BloodView(this, BloodView.Blending.SRGB);
        view.setId(1);
        view.setDarkStatusBarIcons(!dark());
        setContentView(view);
        edgeToEdge();
        view.post(this::hello);
    }

    /** Draw behind transparent system bars; Blood pads the content from the insets. */
    private void edgeToEdge() {
        Window window = getWindow();
        window.setStatusBarColor(Color.TRANSPARENT);
        window.setNavigationBarColor(Color.TRANSPARENT);
        if (Build.VERSION.SDK_INT >= 30) {
            window.setDecorFitsSystemWindows(false);
        } else {
            window.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                    | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        view.post(this::hello);
    }

    private boolean dark() {
        int night = getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK;
        return night == Configuration.UI_MODE_NIGHT_YES;
    }

    private void hello() {
        LocalTime now = LocalTime.now();
        String message = getFilesDir().getPath() + "\n" + LocalDate.now().toEpochDay() + "\n"
                + (now.getHour() * 60 + now.getMinute()) + "\n" + (dark() ? 1 : 0);
        if (!view.postEvent(1, message.getBytes(StandardCharsets.UTF_8))) {
            view.postDelayed(this::hello, 16);
        }
    }
}
