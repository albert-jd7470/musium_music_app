package com.company.musium;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.os.Process;

public class RestartActivity extends Activity {
    private static final String KEY_RESTART_INTENT = "com.company.musium.RESTART_INTENT";
    private static final String KEY_MAIN_PROCESS_PID = "com.company.musium.MAIN_PROCESS_PID";

    public static void triggerRebirth(Context context, Intent nextIntent) {
        nextIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);

        Intent intent = new Intent(context, RestartActivity.class);
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        intent.putExtra(KEY_RESTART_INTENT, nextIntent);
        intent.putExtra(KEY_MAIN_PROCESS_PID, Process.myPid());
        context.startActivity(intent);
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        int mainPid = getIntent().getIntExtra(KEY_MAIN_PROCESS_PID, -1);
        if (mainPid > 0) {
            Process.killProcess(mainPid);
        }

        Intent restartIntent;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            restartIntent = getIntent().getParcelableExtra(KEY_RESTART_INTENT, Intent.class);
        } else {
            @SuppressWarnings("deprecation")
            Intent legacyIntent = getIntent().getParcelableExtra(KEY_RESTART_INTENT);
            restartIntent = legacyIntent;
        }

        if (restartIntent != null) {
            restartIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
            startActivity(restartIntent);
        }

        finish();
        Runtime.getRuntime().exit(0);
    }
}
