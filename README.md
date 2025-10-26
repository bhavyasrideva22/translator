# LinguaFlow - Modern Flutter Translator App 🌍

A beautiful, production-ready Flutter translator app with real-time translation, voice input, and text-to-speech capabilities.

## ✨ Features

- **Multi-language Translation** - Support for 50 languages
- **Voice Input** - Speech-to-text functionality
- **Text-to-Speech** - Listen to translations
- **Translation History** - Local storage of recent translations
- **Light/Dark Theme** - Beautiful Material 3 design
- **Modern UI** - Smooth animations and transitions

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0+)
- Dart SDK (3.0+)

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd linguaflow
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
# For Web
flutter run -d chrome

# For Windows
flutter run -d windows

# For Mobile (Android/iOS)
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── translation.dart         # Translation data model
├── screens/
│   ├── splash_screen.dart       # App splash screen
│   ├── home_screen.dart         # Main translation screen
│   ├── history_screen.dart      # Translation history
│   └── settings_screen.dart    # App settings
├── services/
│   ├── translation_service.dart # Translation logic
│   ├── speech_service.dart     # Speech-to-text & TTS
│   └── storage_service.dart    # Local storage
├── themes/
│   └── app_themes.dart         # App themes (light/dark)
└── utils/
    ├── constants.dart           # App constants
    └── theme_provider.dart     # Theme state management
```

## 🎨 Design

The app features a beautiful Material 3 design with:
- **Soft Color Palette**: Blue primary (#4A8FE7), Mint green secondary (#7AC9A7)
- **Rounded Cards**: Modern card-based UI
- **Smooth Animations**: Transitions and animations throughout
- **Responsive Layout**: Works on all screen sizes

## 🌐 Supported Languages

English, Hindi, Spanish, French, German, Chinese (Simplified & Traditional), Arabic, Russian, Portuguese, Italian, Japanese, Korean, Turkish, Dutch, Greek, Swedish, Danish, Norwegian, Finnish, Polish, Czech, Hungarian, Romanian, Bulgarian, Croatian, Serbian, Ukrainian, Hebrew, Malay, Indonesian, Vietnamese, Thai, Filipino, Bengali, Tamil, Telugu, Kannada, Malayalam, Marathi, Gujarati, Punjabi, Urdu, Sinhala, Swahili, Afrikaans, Icelandic, Latvian, Lithuanian, Slovak, and more!

## 🔧 Configuration

### Using Real Translation API

To use a real translation API (e.g., Google Translate), edit `lib/services/translation_service.dart`:

```dart
// Replace mock implementation with real API call
final response = await http.post(
  Uri.parse('https://your-api-endpoint'),
  headers: {'Authorization': 'Bearer YOUR_API_KEY'},
  body: jsonEncode({'text': text, 'source': sourceLanguage, 'target': targetLanguage}),
);
```

## 📱 Screenshots

- **Splash Screen**: Animated app introduction
- **Home Screen**: Language selection and translation
- **History Screen**: Browse past translations
- **Settings Screen**: Theme and preferences

## 🧪 Testing

The app includes:
- Mock translation service (for testing without API)
- Local storage for translation history
- Theme persistence
- Speech recognition (requires device permissions)

## 📝 Dependencies

- `provider`: State management
- `shared_preferences`: Local storage
- `speech_to_text`: Voice input
- `flutter_tts`: Text-to-speech
- `lottie`: Animations
- `google_fonts`: Typography
- `http`: API calls

## 🎯 Future Enhancements

- [ ] Real translation API integration
- [ ] Offline translation support
- [ ] Translation favorites
- [ ] More languages
- [ ] Share translations
- [ ] Translation accuracy feedback

## 📄 License

This project is created for educational purposes.

## 👨‍💻 Author

Built with Flutter ❤️

---

**Enjoy translating with LinguaFlow!** 🌍✨
