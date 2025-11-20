PeacePulse — Advanced starter project
====================================

How to use:
1. Extract this folder into an empty directory.
2. From terminal inside the folder run:
   flutter create .
   flutter pub get
   flutter run

Notes:
- This zip includes a full `lib/` folder with code for reminders, routine builder, profile, diet planner, quotes, and persistence.
- It includes placeholder audio files in android/app/src/main/res/raw/ so notification channels can reference bundled sounds.
- Lottie animation JSONs and higher-quality audio are placeholders. Replace assets/animations/*.json with real Lottie files from lottiefiles.com and assets/audios/*.mp3 with real mp3s.
- For alarms to reliably play bundled sounds across devices, ensure the files are present under android/app/src/main/res/raw/ (they are included here).
- Emulators sometimes behave differently for background alarms; test on a real device for full verification.

If you want, I can also generate a version that includes real tiny Lottie JSON animations and short mp3 beeps for immediate visual/audio feedback.
