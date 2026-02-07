--- browser/extensions/newtab/mach_commands.py.orig	2025-02-06 00:00:00 UTC
+++ browser/extensions/newtab/mach_commands.py
@@ -38,8 +38,12 @@ sys.path.append(
 )
 WEBEXT_METRICS_PATH = Path("browser", "extensions", "newtab", "webext-glue", "metrics")
 sys.path.append(str(WEBEXT_METRICS_PATH.absolute()))
-import glean_utils
-from run_glean_parser import parse_with_options
+try:
+    import glean_utils
+    from run_glean_parser import parse_with_options
+except ImportError:
+    glean_utils = None
+    parse_with_options = None
 
 FIREFOX_L10N_REPO = "https://github.com/mozilla-l10n/firefox-l10n.git"
 FLUENT_FILE = "newtab.ftl"
