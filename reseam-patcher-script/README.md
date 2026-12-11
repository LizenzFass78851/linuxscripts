# reseam-patcher-script
Patch script to create the reseam apk including your own keystore to sign self-created updates to the apk


- replace the "reseam-self-build.keystore" file with that of your own keystore and write the keystore's own password in the "reseam-self-build.password.txt" file so that the script can use it with the keystore to sign the reseam apk

- For Windows, use the matching `.bat` files. Run them in the same folder as the APK, patcher JAR, patch file, integrations APK, keystore, and password file.

> [!WARNING]
> Java 17 or 21 is required. Java 25 is not compatible with the current ReSeam patching engine. Set `JAVA_HOME` to the compatible JDK/JRE when needed.
