package com.company.musium;

import android.content.Intent;
import androidx.annotation.NonNull;
import com.ryanheise.audioservice.AudioServiceActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends AudioServiceActivity {
    private static final String RESTART_CHANNEL = "com.company.musium/app_restart";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), RESTART_CHANNEL)
            .setMethodCallHandler((call, result) -> {
                if ("restartApp".equals(call.method)) {
                    Intent launchIntent = getPackageManager().getLaunchIntentForPackage(getPackageName());
                    if (launchIntent != null && launchIntent.getComponent() != null) {
                        Intent restartIntent = Intent.makeRestartActivityTask(launchIntent.getComponent());
                        result.success(true);
                        RestartActivity.triggerRebirth(this, restartIntent);
                    } else {
                        result.success(false);
                    }
                } else {
                    result.notImplemented();
                }
            });
    }
}
