@echo off
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
echo === Instalando imagem Android 34 ===
call "C:\Users\julia\AppData\Local\Android\sdk\cmdline-tools\latest\bin\sdkmanager.bat" "system-images;android-34;google_apis_playstore;x86_64"
echo === Criando AVD ===
call "C:\Users\julia\AppData\Local\Android\sdk\cmdline-tools\latest\bin\avdmanager.bat" create avd -n Pixel6_API34 -k "system-images;android-34;google_apis_playstore;x86_64" -d "pixel_6" --force
echo === Pronto! ===
echo Agora inicie o emulador com:
echo   "C:\Users\julia\AppData\Local\Android\sdk\emulator\emulator.exe" -avd Pixel6_API34
pause
