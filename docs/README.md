# SmartChef Clone - DEMIAND Portfolio Project

A comprehensive Flutter portfolio project designed to demonstrate expertise matching the DEMIAND Flutter Developer position requirements.

---

## Project Overview

**SmartChef** is a feature-rich superapp clone that mimics the DEMIAND ecosystem - combining smart kitchen appliance control, recipe management, AI assistance, social features, and e-commerce into a single unified application.

### Why This Project?

DEMIAND is merging their separate apps (Recipe App + WiFi Remote "ПУЛЬТ") into a unified superapp. This project demonstrates:

- Deep understanding of their product ecosystem
- Mastery of Flutter with BLoC/Cubit state management
- Clean Architecture implementation
- IoT device integration patterns
- AI/ML feature integration
- Social network development
- E-commerce catalog systems

---

## Documentation Structure

### Architecture
- [Project Architecture](./architecture/00_project_architecture.md) - Complete system design

### Feature Modules

| Module | Description | Key Technologies |
|--------|-------------|------------------|
| [01. Recipe System](./modules/01_recipe_system.md) | Recipe catalog, filtering, cooking mode | BLoC, Hive cache |
| [02. AI Assistant](./modules/02_ai_assistant.md) | Photo recognition, meal planning, chat | Cubit, streaming |
| [03. Demigram Social](./modules/03_demigram_social.md) | Social feed, posts, following | BLoC, WebSocket |
| [04. IoT Device Control](./modules/04_iot_device_control.md) | WiFi pairing, cooking control | BLoC, mock hardware |
| [05. E-Commerce Catalog](./modules/05_ecommerce_catalog.md) | Products, marketplace integration | Cubit |
| [06. User Profile](./modules/06_user_profile.md) | Auth, settings, preferences | Cubit |

---

## Technical Stack

### State Management (Unified Approach)
- **BLoC** - Complex features with multiple events (Recipes, Devices, Demigram)
- **Cubit** - Simpler features with direct method calls (AI, Shop, Profile)

### Architecture
- Clean Architecture with 3 layers (Data, Domain, Presentation)
- Feature-first folder structure
- Dependency Injection via get_it + injectable

### Key Packages
```yaml
flutter_bloc: ^8.1.3
go_router: ^13.0.1
dio: ^5.4.0
hive_flutter: ^1.1.0
freezed: ^2.4.6
```

---

## Feature Highlights

### 1. Recipe System
- 500+ categorized recipes
- Smart filtering (device type, cooking time, difficulty)
- Step-by-step cooking mode with timers
- Favorites and cooking history
- Offline support with Hive caching

### 2. AI Assistant
- Photo-based recipe search
- Calorie calculator from food photos
- Packaging barcode scanning
- Personalized meal planning
- Streaming chat responses

### 3. Demigram Social Network
- Photo/video recipe posts
- Likes, comments, shares
- Follow system with feed algorithms
- Trending recipes discovery
- User profiles with cooking stats

### 4. IoT Device Control
- WiFi 2.4GHz device discovery
- Real-time status monitoring
- Temperature/time control
- Push notifications on completion
- Mock device client for demo

### 5. E-Commerce Integration
- Product catalog (Air Fryers, Accessories)
- Marketplace price comparison (Wildberries, OZON)
- Digital manuals and tutorials
- Wishlist with price drop alerts
- Deep linking support

### 6. User Profile
- Email + Social login (Google, Apple, VK)
- Dietary preferences management
- Notification settings
- Cooking statistics dashboard
- GDPR-compliant data export

---

## Demo Mode

The project includes a **MockDeviceClient** that simulates real device behavior:

```dart
// No physical hardware needed for demo
final mockDevice = MockDeviceClient(
  deviceId: 'demo-airfryer-001',
  deviceName: 'Demo Air Fryer',
);

// Simulates real device responses
await mockDevice.setTemperature(180);
await mockDevice.startCooking(program: 'french_fries');
```

---

## Getting Started

```bash
# Clone repository
git clone https://github.com/yourusername/smartchef.git
cd smartchef

# Install dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run development
flutter run --flavor dev --target lib/main_dev.dart

# Run tests
flutter test --coverage

# Build release
flutter build apk --flavor prod --target lib/main_prod.dart
```

---

## Project Metrics

| Metric | Target |
|--------|--------|
| Test Coverage | >80% |
| Dart Analysis | 0 issues |
| Lighthouse Accessibility | >95 |
| App Size (APK) | <30MB |
| Cold Start Time | <2s |

---

## Why Hire Me?

This project demonstrates:

1. **Technical Depth** - Clean Architecture, proper state management, testing
2. **Product Understanding** - Deep research into DEMIAND's actual features
3. **Initiative** - Built a working prototype without access to source code
4. **Documentation** - Comprehensive specs showing planning ability
5. **Modern Flutter** - Dart 3, null safety, latest packages

---

## Contact

Ready to discuss how I can contribute to the DEMIAND team!

- Portfolio: [your-portfolio.com]
- LinkedIn: [your-linkedin]
- GitHub: [your-github]
- Email: [your-email]

---

## License

This is a portfolio demonstration project. All DEMIAND trademarks and product names belong to their respective owners.
