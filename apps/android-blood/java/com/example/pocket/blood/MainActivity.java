package com.example.pocket.blood;

import android.app.Activity;
import android.content.res.Configuration;
import android.os.Bundle;
import android.view.View;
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
        view = new BloodView(this);
        view.setId(1);
        view.setDarkStatusBarIcons(!dark());
        setContentView(view);
        view.post(this::hello);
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
