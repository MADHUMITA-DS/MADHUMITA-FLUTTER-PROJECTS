# Crypto Wallet Tracker

A modern cryptocurrency tracking app built with Flutter featuring a dark theme UI and ready for live API integration.

## Features

✅ **Current Implementation:**
- Beautiful dark theme with neon accents
- Splash screen with smooth animations
- Bottom navigation with 3 tabs (Home, Portfolio, Settings)
- Scrollable crypto list with dummy data
- Pull-to-refresh functionality
- Responsive crypto cards showing price and 24h change
- Clean, modular code structure

🚀 **Ready for Integration:**
- API service placeholder for live data
- JSON serialization support
- Error handling
- Loading states
- Easy data model structure

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── screens/
│   ├── splash_screen.dart    # Animated splash screen
│   ├── home_screen.dart      # Main crypto list
│   ├── portfolio_screen.dart # Portfolio placeholder
│   └── settings_screen.dart  # Settings placeholder
├── widgets/
│   ├── bottom_nav.dart       # Navigation handler
│   └── crypto_card.dart      # Reusable crypto card
├── themes/
│   └── app_theme.dart        # Dark theme configuration
├── models/
│   └── crypto.dart           # Crypto data model
├── services/
│   └── api_service.dart      # API integration placeholder
└── utils/
    └── constants.dart        # Dummy data & formatting
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.13.0)
- Dart SDK (>=3.1.0)
- Android Studio / VS Code
- Android/iOS emulator or physical device

### Installation

1. **Clone/Download** the project files
2. **Copy files** into your Flutter project following the folder structure above
3. **Update pubspec.yaml** with the provided dependencies
4. **Install dependencies:**
   ```bash
   flutter pub get
   ```
5. **Run the app:**
   ```bash
   flutter run
   ```

### Asset Setup (Optional)
Create placeholder crypto icons in `assets/images/`:
- bitcoin.png
- ethereum.png
- bnb.png
- cardano.png
- solana.png
- polkadot.png
- dogecoin.png
- avalanche.png

## Theme Colors

The app uses a modern dark crypto theme:

- **Primary Background:** `#121212`
- **Secondary Background:** `#1E1E1E`
- **Card Background:** `#2C2C2C`
- **Accent Colors:**
    - Cyan: `#00FFFF` (navigation)
    - Green: `#00FF88` (positive changes)
    - Red: `#FF4444` (negative changes)
    - Orange: `#FF8C00` (icons & highlights)

## API Integration Guide

To connect with live crypto data:

1. **Replace dummy data in `services/api_service.dart`:**
   ```dart
   static Future<List<Crypto>> getCryptocurrencies() async {
     // Replace with actual HTTP call
     final response = await http.get(
       Uri.parse('https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=20'),
     );
     // Parse and return real data
   }
   ```

2. **Update dummy data in `utils/constants.dart`** to use live API endpoints

3. **Add error handling** for network failures

4. **Implement caching** for offline support

## Customization

### Adding New Screens
1. Create new screen file in `screens/`
2. Add navigation in `widgets/bottom_nav.dart`
3. Update bottom navigation bar items

### Modifying Theme
Update colors in `themes/app_theme.dart` to match your brand

### Adding New Crypto Cards
Update the dummy data in `utils/constants.dart` or integrate with live API

## Dependencies

- `http: ^1.1.0` - API calls
- `provider: ^6.0.5` - State management
- `shared_preferences: ^2.2.2` - Local storage
- `json_annotation: ^4.8.1` - JSON serialization

## Screenshots

The app features:
- Smooth splash screen with logo animation
- Clean crypto list with price cards
- Intuitive bottom navigation
- Pull-to-refresh functionality
- Consistent dark theme throughout

## Next Steps

1. **API Integration:** Connect to CoinGecko or CoinMarketCap API
2. **Portfolio Features:** Add buy/sell tracking
3. **Price Alerts:** Push notifications for price changes
4. **Charts:** Add price history graphs
5. **Search:** Implement crypto search functionality

## Support

For issues or questions about the code structure, refer to the inline comments and documentation in each file.