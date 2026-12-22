# Los avisos programados se guardan en el teléfono como JSON y se leen por el nombre de sus clases y campos.
# Sin esto, la versión final (R8) los renombra: fallan al programarse o tras actualizar la app.
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepattributes Signature, *Annotation*, InnerClasses, EnclosingMethod
