# Project-specific R8/ProGuard rules for Novelist.
# Intentionally minimal: Flutter plugins ship their own consumer rules, and the
# app uses generated Hive / json_serializable adapters rather than reflection.

# Flutter's embedding references optional Google Play Core classes (deferred
# components / split install), which this app does not bundle. AGP 8 makes R8
# fail on missing classes, so silence those references. No behavior change:
# the classes are absent and the code paths using them are never reached.
-dontwarn com.google.android.play.core.**
