package com.familia.medicinasmama;

import android.app.AlarmManager;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.PowerManager;
import android.provider.Settings;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

/** Revisa y abre los ajustes que dejan sonar las alarmas con el teléfono bloqueado. */
@CapacitorPlugin(name = "Ajustes")
public class AjustesPlugin extends Plugin {

    @PluginMethod
    public void estado(PluginCall call) {
        Context c = getContext();
        boolean exactas = true;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
            exactas = am.canScheduleExactAlarms();
        }
        PowerManager pm = (PowerManager) c.getSystemService(Context.POWER_SERVICE);
        JSObject r = new JSObject();
        r.put("exactas", exactas);
        r.put("bateria", pm.isIgnoringBatteryOptimizations(c.getPackageName()));
        r.put("marca", Build.MANUFACTURER);
        r.put("android", Build.VERSION.SDK_INT);
        call.resolve(r);
    }

    private boolean abrir(String accion, boolean conPaquete) {
        try {
            Intent i = conPaquete ? new Intent(accion, Uri.parse("package:" + getContext().getPackageName())) : new Intent(accion);
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(i);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    @PluginMethod
    public void pedirBateria(PluginCall call) {
        if (!abrir(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, true)
            && !abrir(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS, false)) {
            abrir(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, true);
        }
        call.resolve();
    }

    @PluginMethod
    public void pedirExactas(PluginCall call) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || !abrir(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, true)) {
            abrir(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, true);
        }
        call.resolve();
    }

    @PluginMethod
    public void abrirApp(PluginCall call) {
        abrir(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, true);
        call.resolve();
    }
}
