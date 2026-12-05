# morphe-patcher-script
Patch script to create the morphe apk including your own keystore to sign self-created updates to the apk


- replace the "morphe-self-build.keystore" file with that of your own keystore and write the keystore's own password in the "morphe-self-build.password.txt" file so that the script can use it with the keystore to sign the morphe apk

- For Windows, use the matching `.bat` files. Run them in the same folder as the APK, patcher JAR, patch file, integrations APK, keystore, and password file.
