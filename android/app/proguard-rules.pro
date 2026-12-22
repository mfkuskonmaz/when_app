# google_mlkit_text_recognition tüm alfabelerin sınıflarına başvurur, ancak
# uygulama yalnızca Latin tanıyıcıyı içerir ve kullanır (scan_providers.dart).
# Başka bir alfabe eklenirse paketi bağımlılıklara eklenip satırı silinmeli.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
