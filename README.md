# AnimeStream - Modern Anime Streaming App

Aplikasi streaming anime modern dengan desain Neo-Brutalism + Playful Minimal UI yang dibangun menggunakan Flutter.

## Features

- 🎬 **Home Screen** - Latest episodes, ongoing anime, popular, dan recommendations
- 🔍 **Search** - Cari anime favorit dengan mudah
- 📺 **Anime Detail** - Informasi lengkap anime (synopsis, genres, episodes)
- ▶️ **Video Player** - Streaming dengan multiple quality options
- 🎨 **Neo-Brutalism Design** - Bold borders, vibrant colors, playful shadows
- 📱 **Responsive** - Support phone & tablet (12 inch)
- 🌙 **Dark Mode** - Light & dark theme support

## Tech Stack

- **Framework**: Flutter 3.38.4
- **State Management**: BLoC (flutter_bloc)
- **Video Player**: better_player
- **Networking**: http
- **Caching**: cached_network_image, shared_preferences
- **UI**: Google Fonts, Shimmer effects

## Project Structure

```
lib/
├── main.dart                 # Entry point & routing
├── models/                   # Data models
│   ├── anime.dart
│   └── episode.dart
├── services/                 # API services
│   └── samehadaku_api.dart
├── blocs/                    # BLoC state management
│   ├── home/
│   ├── search/
│   └── anime_detail/
├── screens/                  # UI screens
│   ├── home_screen.dart
│   ├── search_screen.dart
│   ├── anime_detail_screen.dart
│   └── video_player_screen.dart
├── widgets/                  # Reusable widgets
│   ├── anime_card.dart
│   └── section_header.dart
└── utils/                    # Utilities
    └── theme.dart            # Neo-Brutalism theme
```

## Getting Started

### Prerequisites

- Flutter SDK 3.38.4 or higher
- Android SDK 36.0.0
- Android device/emulator

### Installation

1. Clone repository
```bash
git clone https://github.com/YogsMaul/Apps_Streaming_Anime.git
cd Apps_Streaming_Anime
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## API Endpoints

Aplikasi ini menggunakan Samehadaku API:

- `/anime` - Get all anime
- `/latest` - Latest episodes
- `/ongoing` - Ongoing anime
- `/populer` - Popular anime
- `/rekomendasi` - Recommendations
- `/search?keyword=` - Search anime
- `/anime?id=` - Anime detail
- `/episode?id=` - Episode detail & players

## Design System

### Colors (Neo-Brutalism)

- **Primary**: Indigo (#6366F1)
- **Secondary**: Amber (#F59E0B)
- **Accent**: Pink (#EC4899)
- **Success**: Green (#10B981)
- **Error**: Red (#EF4444)

### Typography

- **Font**: Space Grotesk (Google Fonts)
- Bold borders (3px)
- Brutal shadows (4px offset, no blur)

## Screenshots

[Add screenshots here]

## License

This project is for educational purposes only.

## Credits

- API: Samehadaku
- Design: Neo-Brutalism + Playful Minimal UI
- Built with ❤️ using Flutter
