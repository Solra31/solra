package com.solra.library;

import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import org.json.JSONArray;
import org.json.JSONObject;

/** Stores release reminders sent from the web UI and schedules them with AlarmManager. */
public final class Reminders {
    static final String PREFS = "solra_reminders", KEY = "list", CHANNEL = "releases";
    private Reminders() {}

    static void ensureChannel(Context c) {
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm.getNotificationChannel(CHANNEL) == null) {
                NotificationChannel ch = new NotificationChannel(CHANNEL, "Lịch phát hành", NotificationManager.IMPORTANCE_DEFAULT);
                ch.setDescription("Nhắc trước ngày phát hành của các bộ đang theo dõi");
                nm.createNotificationChannel(ch);
            }
        }
    }

    private static PendingIntent pending(Context c, int code, String title, String text) {
        Intent i = new Intent(c, ReminderReceiver.class);
        i.setAction("com.solra.library.REMIND");
        i.putExtra("title", title);
        i.putExtra("text", text);
        i.putExtra("code", code);
        int flags = PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0);
        return PendingIntent.getBroadcast(c, code, i, flags);
    }

    /** Replaces all scheduled reminders with the given JSON list [{id,t,title,text}]. */
    static void replace(Context c, String json) {
        SharedPreferences sp = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        cancelAll(c, sp.getString(KEY, "[]"));
        sp.edit().putString(KEY, json == null ? "[]" : json).apply();
        scheduleAll(c, json);
    }

    static void scheduleAll(Context c, String json) {
        ensureChannel(c);
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        long now = System.currentTimeMillis();
        try {
            JSONArray a = new JSONArray(json == null ? "[]" : json);
            for (int k = 0; k < a.length(); k++) {
                JSONObject o = a.getJSONObject(k);
                long t = o.getLong("t");
                if (t < now - 60000) continue;
                String id = o.getString("id");
                PendingIntent pi = pending(c, id.hashCode(), o.optString("title"), o.optString("text"));
                if (Build.VERSION.SDK_INT >= 23) am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, Math.max(t, now + 1000), pi);
                else am.set(AlarmManager.RTC_WAKEUP, Math.max(t, now + 1000), pi);
            }
        } catch (Exception e) { /* malformed list: nothing scheduled */ }
    }

    static void cancelAll(Context c, String json) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        try {
            JSONArray a = new JSONArray(json == null ? "[]" : json);
            for (int k = 0; k < a.length(); k++) {
                String id = a.getJSONObject(k).getString("id");
                am.cancel(pending(c, id.hashCode(), "", ""));
            }
        } catch (Exception e) { /* ignore */ }
    }

    static void reschedule(Context c) {
        scheduleAll(c, c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, "[]"));
    }
}
