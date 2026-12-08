package com.cantoo.plugins.aac;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "Aac")
public class AacPlugin extends Plugin {

    private static final String UNAVAILABLE =
        "Automatic Assessment Configuration is only available on iOS.";

    @PluginMethod
    public void start(PluginCall call) {
        call.unavailable(UNAVAILABLE);
    }

    @PluginMethod
    public void stop(PluginCall call) {
        call.unavailable(UNAVAILABLE);
    }

    @PluginMethod
    public void isActive(PluginCall call) {
        JSObject result = new JSObject();
        result.put("active", false);
        call.resolve(result);
    }
}
