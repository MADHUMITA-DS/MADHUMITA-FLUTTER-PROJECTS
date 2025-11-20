

## 🎵 GenreX Music — Flutter Jamendo API App

GenreX Music is a modern Flutter application that allows users to **discover music genres, explore tracks, and listen to songs** using the **Jamendo Music API**.
The app features a smooth, gradient-rich UI, real-time data fetching, and interactive animations powered by Flutter and Provider state management.

---

### 🚀 Features

* 🎧 **Browse Genres** — Explore music genres with gradient cards and emoji icons.
* 🔍 **Search Songs** — Search tracks instantly using the integrated search bar.
* 💾 **Favorites** — Mark songs as favorites and manage your personal playlist.
* ▶️ **Mini Player** — Floating mini music player with play/pause controls.
* ⚡ **Animated UI** — Smooth transitions, scaling effects, and hero animations for an immersive experience.
* 🌐 **Jamendo API Integration** — Fetches live music and genre data dynamically.

---

### 🧱 Project Structure

```
lib/
│
├── main.dart
│
├── models/
│   ├── genre.dart
│   └── song.dart
│
├── providers/
│   └── jamendo_provider.dart
│
├── screens/
│   └── home_screen.dart
│
├── widgets/
│   ├── search_bar_widget.dart
│   ├── mini_player.dart
│   └── animations.dart  ← (modular animation widgets)
│
└── utils/
    └── api_service.dart (optional helper for Jamendo API)
```

---

### 🎬 Animations Used

| Animation             | Widget                                | Purpose                             |
| --------------------- | ------------------------------------- | ----------------------------------- |
| **AnimatedSwitcher**  | Switch between song list & genre grid | Smooth content transitions          |
| **AnimatedFadeSlide** | Custom animation widget               | Fades and slides content on appear  |
| **AnimatedScale**     | Used in song tiles                    | Adds “now playing” bounce effect    |
| **Hero Animation**    | Genre icons                           | Seamless transition between screens |

💡 These animations are modularized in `widgets/animations.dart` for clean and reusable UI motion.

---

### ⚙️ Setup Instructions

#### 1️⃣ Clone the repository

```bash
git clone https://github.com/yourusername/genrex_music.git
cd genrex_music
```

#### 2️⃣ Install dependencies

```bash
flutter pub get
```

#### 3️⃣ Run the app

```bash
flutter run
```

Make sure you have a connected emulator or physical device.

---

### 🔑 API Configuration

You’ll need a **Jamendo Developer API key**:
👉 [Get your free API key here](https://developer.jamendo.com/v3.0)

Then, add it to your provider or `.env` file (depending on your setup):

```dart
const String jamendoApiKey = 'YOUR_API_KEY_HERE';
```

---

### 🧠 Tech Stack

* **Flutter** — UI framework
* **Provider** — State management
* **Jamendo API** — Music data
* **Dart** — Programming language

---

### 🎨 UI Design Highlights

* Gradient backgrounds with dark theme
* Rounded cards and shadow depth
* Emoji-based genre visuals
* Smooth scrolling lists
* Consistent spacing and typography

---

### 🧪 Testing

You can add unit tests for:

* Genre loading
* Song fetching
* Favorite management
* API response validation

Example:

```bash
flutter test
```


---

### 📝 License

This project is open-source and available under the **MIT License**.

---

Would you like me to include **screenshots section** (with markdown image examples and placeholders) for your README too? It makes your GitHub page look more professional.
