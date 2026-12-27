#!/system/bin/sh
# Vanadium SystemWebView — Magisk Module Install Script
# This script runs during module installation via Magisk Manager.

SKIPUNZIP=1

# Print module banner
ui_print "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ui_print "  Vanadium SystemWebView"
ui_print "  Adding Vanadium as a WebView provider"
ui_print "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Require a mounting metamodule on KernelSU v2/v3+
if [ "$KSU" = "true" ] && [ "${KSU_VER_CODE:-20000}" -ge 20000 ] && [ ! -d "/data/adb/metamodule" ]; then
    abort "! ERROR: KernelSU requires a mounting metamodule (e.g. meta-overlayfs). Install one, reboot, then install this module again."
fi

# Extract module files
ui_print "- Extracting module files..."
unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2

# Remove the earlier overlay package, which was built without Vanadium's signer.
rm -f "$MODPATH/system/product/overlay/VanadiumWebViewOverlay.apk"

# Verify the APK exists in the zip
if [ ! -f "$MODPATH/system/app/webview/webview.apk" ]; then
    abort "! ERROR: webview.apk not found in module zip. Aborting installation."
fi
if [ ! -f "$MODPATH/system/app/VanadiumConfig/VanadiumConfig.apk" ]; then
    abort "! ERROR: VanadiumConfig.apk not found in module zip. Aborting installation."
fi
if [ ! -f "$MODPATH/system/product/overlay/VanadiumWebViewProviderOverlay.apk" ]; then
    abort "! ERROR: Vanadium WebView provider overlay not found in module zip. Aborting installation."
fi

# Set permissions
ui_print "- Setting permissions..."
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/system/app/webview" 0 0 0755 0644
set_perm "$MODPATH/system/app/webview/webview.apk" 0 0 0644

# Set the system-app SELinux context on the APKs and overlay
if [ -x "$(command -v chcon)" ]; then
    ui_print "- Setting SELinux context..."
    chcon u:object_r:system_file:s0 "$MODPATH/system/app/webview/webview.apk" 2>/dev/null || true
    chcon u:object_r:system_file:s0 "$MODPATH/system/app/VanadiumConfig/VanadiumConfig.apk" 2>/dev/null || true
    chcon u:object_r:system_file:s0 "$MODPATH/system/product/overlay/VanadiumWebViewProviderOverlay.apk" 2>/dev/null || true
fi

# Refresh APK timestamps and clear PackageManager cache so Android re-parses updated system APKs
ui_print "- Clearing package cache..."
touch "$MODPATH/system/app/webview/webview.apk" \
      "$MODPATH/system/app/VanadiumConfig/VanadiumConfig.apk" \
      "$MODPATH/system/product/overlay/VanadiumWebViewProviderOverlay.apk"
rm -rf /data/system/package_cache/*

ui_print "- Done! Reboot to apply."
ui_print ""
