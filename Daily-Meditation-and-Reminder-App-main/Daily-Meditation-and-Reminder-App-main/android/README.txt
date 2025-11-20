This folder contains res/raw notification sound placeholders.
To have a full Android project, run `flutter create .` in the extracted folder.
Then copy the files from android/app/src/main/res/raw/ into your project's android/app/src/main/res/raw/ directory.
Also ensure AndroidManifest.xml contains:
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
