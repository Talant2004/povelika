# Инструкции по сборке Povelika

## Требования

### Системные требования
- **ОС**: Windows 10/11, macOS 10.14+, Ubuntu 18.04+
- **RAM**: Минимум 8 ГБ, рекомендуется 16 ГБ
- **Диск**: 10 ГБ свободного места
- **Процессор**: x64 архитектура

### Программное обеспечение
- **Flutter SDK**: 3.8.1 или выше
- **Dart SDK**: 3.0.0 или выше
- **Android Studio**: 2023.1 или выше (для Android)
- **Xcode**: 14.0 или выше (для iOS)
- **Git**: 2.30 или выше

### Устройства
- **DJI RC Pro**: Android 10, 4 ГБ RAM
- **DJI Mavic 3T**: С тепловизионной камерой
- **SD-карта**: Минимум 32 ГБ, рекомендуется 64 ГБ

## Установка зависимостей

### 1. Установка Flutter

#### Windows
```bash
# Скачайте Flutter SDK с https://flutter.dev/docs/get-started/install/windows
# Распакуйте в C:\flutter
# Добавьте C:\flutter\bin в PATH

# Проверьте установку
flutter doctor
```

#### macOS
```bash
# Установка через Homebrew
brew install flutter

# Или скачайте с https://flutter.dev/docs/get-started/install/macos
# Распакуйте в ~/flutter
# Добавьте ~/flutter/bin в PATH

# Проверьте установку
flutter doctor
```

#### Ubuntu
```bash
# Скачайте Flutter SDK
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.8.1-stable.tar.xz
tar xf flutter_linux_3.8.1-stable.tar.xz

# Переместите в /opt/flutter
sudo mv flutter /opt/flutter
sudo chown -R $USER:$USER /opt/flutter

# Добавьте в PATH
echo 'export PATH="$PATH:/opt/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Проверьте установку
flutter doctor
```

### 2. Настройка Android (для DJI RC Pro)

```bash
# Установите Android Studio
# Скачайте с https://developer.android.com/studio

# Установите Android SDK
flutter doctor --android-licenses

# Настройте переменные окружения
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools
```

### 3. Настройка iOS (опционально)

```bash
# Установите Xcode из App Store
# Установите Xcode Command Line Tools
sudo xcode-select --install

# Установите CocoaPods
sudo gem install cocoapods
```

## Сборка приложения

### 1. Клонирование репозитория

```bash
git clone <repository-url>
cd povelika
```

### 2. Установка зависимостей

```bash
# Установка пакетов Flutter
flutter pub get

# Генерация кода
flutter packages pub run build_runner build
```

### 3. Сборка для Android

#### Debug сборка
```bash
flutter build apk --debug
```

#### Release сборка
```bash
flutter build apk --release
```

#### AAB сборка (для Google Play)
```bash
flutter build appbundle --release
```

### 4. Сборка для iOS

```bash
flutter build ios --release
```

## Установка на DJI RC Pro

### 1. Подготовка устройства

```bash
# Включите режим разработчика
# Настройки → О телефоне → Номер сборки (нажать 7 раз)

# Включите отладку по USB
# Настройки → Для разработчиков → Отладка по USB

# Включите установку из неизвестных источников
# Настройки → Безопасность → Неизвестные источники
```

### 2. Установка через ADB

```bash
# Подключите DJI RC Pro к компьютеру
# Убедитесь, что устройство обнаружено
adb devices

# Установите APK
adb install build/app/outputs/flutter-apk/app-release.apk
```

### 3. Установка через SD-карту

```bash
# Скопируйте APK на SD-карту
cp build/app/outputs/flutter-apk/app-release.apk /path/to/sd/card/

# Вставьте SD-карту в DJI RC Pro
# Откройте файловый менеджер
# Найдите и установите APK файл
```

## Настройка DJI Mobile SDK

### 1. Получение App Key

1. Зарегистрируйтесь на [DJI Developer](https://developer.dji.com/)
2. Создайте новое приложение
3. Получите App Key
4. Добавьте App Key в настройки приложения

### 2. Настройка разрешений

Добавьте в `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.CHANGE_WIFI_STATE" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### 3. Настройка ProGuard

Добавьте в `android/app/proguard-rules.pro`:

```proguard
-keep class dji.** { *; }
-keep class com.dji.** { *; }
-keep class com.secneo.sdk.** { *; }
```

## Тестирование

### 1. Запуск тестов

```bash
# Запуск всех тестов
flutter test

# Запуск конкретного теста
flutter test test/widget_test.dart

# Запуск с покрытием
flutter test --coverage
```

### 2. Тестирование на устройстве

```bash
# Запуск в debug режиме
flutter run --debug

# Запуск в release режиме
flutter run --release

# Запуск с горячей перезагрузкой
flutter run --hot
```

### 3. Тестирование производительности

```bash
# Профилирование
flutter run --profile

# Анализ производительности
flutter run --trace-startup
```

## Отладка

### 1. Логи

```bash
# Просмотр логов Android
adb logcat | grep povelika

# Просмотр логов Flutter
flutter logs

# Просмотр логов DJI
adb logcat | grep DJI
```

### 2. Отладка базы данных

```bash
# Подключение к SQLite
adb shell
sqlite3 /data/data/com.example.povelika/databases/povelika.db
.tables
.schema
```

### 3. Отладка файлов

```bash
# Просмотр файлов приложения
adb shell
ls /sdcard/Android/data/com.example.povelika/files/
```

## Оптимизация

### 1. Размер APK

```bash
# Анализ размера APK
flutter build apk --analyze-size

# Создание разделенного APK
flutter build apk --split-per-abi
```

### 2. Производительность

```bash
# Анализ производительности
flutter run --profile
# Откройте DevTools в браузере
```

### 3. Память

```bash
# Мониторинг памяти
adb shell dumpsys meminfo com.example.povelika
```

## Развертывание

### 1. Подготовка к релизу

```bash
# Очистка проекта
flutter clean
flutter pub get

# Сборка release версии
flutter build apk --release
```

### 2. Подписание APK

```bash
# Создание keystore
keytool -genkey -v -keystore povelika-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias povelika

# Подписание APK
jarsigner -verbose -sigalg SHA1withRSA -digestalg SHA1 -keystore povelika-key.jks app-release-unsigned.apk povelika

# Выравнивание APK
zipalign -v 4 app-release-unsigned.apk app-release-signed.apk
```

### 3. Распространение

```bash
# Создание установочного пакета
# Включите APK, инструкции и README в ZIP архив
```

## Устранение неполадок

### 1. Ошибки сборки

```bash
# Очистка кэша
flutter clean
flutter pub get
flutter packages pub run build_runner clean
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 2. Ошибки зависимостей

```bash
# Обновление зависимостей
flutter pub upgrade

# Проверка конфликтов
flutter pub deps
```

### 3. Ошибки Android

```bash
# Очистка Android кэша
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### 4. Ошибки iOS

```bash
# Очистка iOS кэша
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
flutter clean
flutter pub get
```

## Поддержка

При возникновении проблем:

1. Проверьте логи приложения
2. Убедитесь, что все зависимости установлены
3. Проверьте совместимость версий
4. Создайте issue в репозитории с подробным описанием

## Дополнительные ресурсы

- [Flutter Documentation](https://flutter.dev/docs)
- [DJI Mobile SDK Documentation](https://developer.dji.com/mobile-sdk/documentation/)
- [Android Development Guide](https://developer.android.com/guide)
- [iOS Development Guide](https://developer.apple.com/documentation/)
