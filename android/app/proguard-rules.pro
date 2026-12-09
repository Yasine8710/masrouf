# R8 rules for release builds (Flutter adds this file automatically).

# Receipt scan (google_mlkit_text_recognition) only uses the Latin recognizer.
# The plugin also references the Chinese, Devanagari, Japanese and Korean
# recognizers, which ship as separate optional packages we don't include.
# Without these lines R8 stops the release build with "Missing class".
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
