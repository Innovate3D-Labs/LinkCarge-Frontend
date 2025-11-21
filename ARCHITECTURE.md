# LinkCarge - Architecture & Code Quality

## 🏛️ Architektur-Überblick

### Clean Architecture Pattern

```
┌─────────────────────────────────────────────────┐
│              Presentation Layer                  │
│  (Screens, Widgets, UI Components)              │
│  ┌─────────────────────────────────────┐        │
│  │  Screen renders based on State      │        │
│  │  User interactions trigger Actions  │        │
│  └─────────────────────────────────────┘        │
└───────────────────┬─────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│          Business Logic Layer                    │
│        (Providers, State Management)             │
│  ┌─────────────────────────────────────┐        │
│  │  StateNotifier (Riverpod)           │        │
│  │  - Holds State                      │        │
│  │  - Handles Business Logic           │        │
│  │  - Calls Services                   │        │
│  └─────────────────────────────────────┘        │
└───────────────────┬─────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│              Data Layer                          │
│         (Services, Repositories)                 │
│  ┌─────────────────────────────────────┐        │
│  │  API Service (Retrofit + Dio)       │        │
│  │  Auth Service (OAuth)               │        │
│  │  Location Service (GPS)             │        │
│  │  Storage Service (Local)            │        │
│  └─────────────────────────────────────┘        │
└───────────────────┬─────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│              External Systems                    │
│  (Backend API, Tesla API, Stripe, etc.)         │
└─────────────────────────────────────────────────┘
```

---

## 📦 Folder Structure Rationale

### `/lib/core/`
**Zweck**: Shared, app-wide Code

- **`constants/`**: Konfiguration, die sich nicht ändert
  - `app_colors.dart`: Design System Colors
  - `app_strings.dart`: Alle UI-Texte (i18n-ready)
  - `app_config.dart`: API URLs, Feature Flags

- **`models/`**: Datenstrukturen
  - Immutable classes
  - JSON serialization mit `json_serializable`
  - Business logic methods (z.B. `distanceFrom()`)

- **`services/`**: External interactions
  - `api_service.dart`: REST API mit Retrofit
  - `auth_service.dart`: OAuth flow
  - `location_service.dart`: GPS, Geocoding
  - `storage_service.dart`: SharedPreferences wrapper

- **`providers/`**: Global state
  - `auth_provider.dart`: User session
  - `theme_provider.dart`: Dark mode

- **`theme/`**: UI styling
  - `app_theme.dart`: ThemeData für Light/Dark

### `/lib/features/`
**Zweck**: Feature-based modules (vertical slicing)

Jedes Feature ist self-contained:
```
feature/
├── screens/         # UI
├── providers/       # Feature-specific state
└── widgets/         # Feature-specific components (optional)
```

**Vorteile**:
- Klare Grenzen zwischen Features
- Einfach zu testen
- Team kann parallel arbeiten
- Leicht zu entfernen/ersetzen

### `/lib/shared/`
**Zweck**: Reusable UI components

- `widgets/`: Dumb components ohne Business Logic
  - `custom_button.dart`: Styled buttons
  - `loading_widget.dart`: Loading states
  - `error_widget.dart`: Error states
  - `charger_card.dart`: Reusable card

---

## 🔄 State Management (Riverpod)

### Warum Riverpod?

1. **Type-safe**: Compile-time errors statt Runtime crashes
2. **Testable**: Easy mocking
3. **Performance**: Fine-grained rebuilds
4. **DI built-in**: No need for `InheritedWidget`

### Provider Types in LinkCarge

```dart
// 1. Provider - Immutable dependency injection
final apiServiceProvider = Provider((ref) {
  return ApiService(dio);
});

// 2. StateNotifierProvider - Mutable state
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

// 3. FutureProvider - Async data (nicht verwendet, wir nutzen StateNotifier)
```

### State Pattern

```dart
// State class (immutable)
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({User? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Notifier (business logic)
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState());

  Future<void> login() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _authService.login();
      state = state.copyWith(user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
```

### Watching State in UI

```dart
class ProfileScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    
    if (authState.isLoading) return LoadingWidget();
    if (authState.error != null) return ErrorWidget(authState.error);
    
    return Text(authState.user.name);
  }
}
```

---

## 🌐 API Integration (Retrofit + Dio)

### Warum Retrofit?

- **Type-safe**: Code generation verhindert Tippfehler
- **Less boilerplate**: Annotations statt manueller Requests
- **Interceptors**: Auth tokens, logging, error handling

### Service Definition

```dart
@RestApi(baseUrl: AppConfig.baseUrl)
abstract class ApiService {
  factory ApiService(Dio dio) = _ApiService;

  @GET('/chargers')
  Future<List<Charger>> getChargers({
    @Query('lat') double? latitude,
    @Query('lng') double? longitude,
  });

  @POST('/bookings')
  Future<Booking> createBooking(@Body() Map<String, dynamic> data);
}
```

### Dio Setup (mit Interceptors)

```dart
Dio createDio(String? authToken) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: Duration(seconds: 30),
    headers: {
      'Authorization': authToken != null ? 'Bearer $authToken' : null,
    },
  ));

  // Logging
  dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

  // Error handling
  dio.interceptors.add(InterceptorsWrapper(
    onError: (error, handler) {
      if (error.response?.statusCode == 401) {
        // Trigger token refresh
      }
      return handler.next(error);
    },
  ));

  return dio;
}
```

---

## 🔐 Security Best Practices

### 1. Token Storage
```dart
// ✅ RICHTIG: flutter_secure_storage
final storage = FlutterSecureStorage();
await storage.write(key: 'access_token', value: token);

// ❌ FALSCH: SharedPreferences (nicht verschlüsselt!)
```

### 2. Input Validation
```dart
// ✅ RICHTIG: Server-side validation
validator: (value) {
  if (value?.isEmpty ?? true) return 'Required';
  if (!EmailValidator.validate(value!)) return 'Invalid email';
  return null;
}

// ❌ FALSCH: Nur Client-side validation
```

### 3. Secrets Management
```dart
// ✅ RICHTIG: Environment variables
class Env {
  static const String apiKey = String.fromEnvironment('API_KEY');
}

// ❌ FALSCH: Hardcoded in Code
const apiKey = 'sk_live_123456'; // NEVER!
```

### 4. API Key Protection

**Android** (`android/app/proguard-rules.pro`):
```proguard
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
```

**iOS** (`Info.plist`): Use scheme-based configuration

---

## 🧪 Testing Strategy

### Unit Tests
```dart
// Provider Tests
test('login success updates user state', () async {
  final container = ProviderContainer(
    overrides: [
      authServiceProvider.overrideWithValue(mockAuthService),
    ],
  );

  when(mockAuthService.login()).thenAnswer((_) async => testUser);

  await container.read(authProvider.notifier).login();

  expect(container.read(authProvider).user, equals(testUser));
});
```

### Widget Tests
```dart
testWidgets('ChargerCard displays title and price', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ChargerCard(charger: testCharger, onTap: () {}),
    ),
  );

  expect(find.text(testCharger.title), findsOneWidget);
  expect(find.text(testCharger.formattedPrice), findsOneWidget);
});
```

### Integration Tests
```dart
testWidgets('complete booking flow', (tester) async {
  await tester.pumpWidget(MyApp());

  // Navigate to charger
  await tester.tap(find.byType(ChargerCard).first);
  await tester.pumpAndSettle();

  // Tap Book Now
  await tester.tap(find.text('Book Now'));
  await tester.pumpAndSettle();

  // Select date
  await tester.tap(find.text('15'));
  await tester.pumpAndSettle();

  // Confirm
  await tester.tap(find.text('Confirm Booking'));
  await tester.pumpAndSettle();

  expect(find.text('Booking confirmed!'), findsOneWidget);
});
```

---

## 📊 Performance Optimizations

### 1. Image Caching
```dart
CachedNetworkImage(
  imageUrl: charger.photo,
  memCacheWidth: 800, // Resize in memory
  placeholder: (context, url) => ShimmerLoading(),
);
```

### 2. List Performance
```dart
// ✅ RICHTIG: ListView.builder (lazy loading)
ListView.builder(
  itemCount: chargers.length,
  itemBuilder: (context, index) => ChargerCard(chargers[index]),
);

// ❌ FALSCH: ListView mit .map() (loads all at once)
```

### 3. Const Widgets
```dart
// ✅ RICHTIG: Const reduziert rebuilds
const SizedBox(height: 16)
const Divider()

// ❌ FALSCH: Nicht-const für statische Widgets
SizedBox(height: 16) // Wird bei jedem rebuild neu erstellt
```

### 4. Provider Granularity
```dart
// ✅ RICHTIG: Fine-grained providers
final userNameProvider = Provider((ref) {
  return ref.watch(authProvider.select((state) => state.user?.name));
});

// ❌ FALSCH: Watch entire state (rebuilds on any change)
final authState = ref.watch(authProvider);
```

---

## 🚨 Error Handling

### 1. Try-Catch Pattern
```dart
Future<void> loadChargers() async {
  state = state.copyWith(isLoading: true, error: null);

  try {
    final chargers = await _apiService.getChargers();
    state = state.copyWith(chargers: chargers, isLoading: false);
  } on DioException catch (e) {
    state = state.copyWith(
      isLoading: false,
      error: _handleDioError(e),
    );
  } catch (e) {
    state = state.copyWith(
      isLoading: false,
      error: 'Unexpected error: ${e.toString()}',
    );
  }
}

String _handleDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
      return 'Connection timeout. Check your internet.';
    case DioExceptionType.badResponse:
      return 'Server error: ${e.response?.statusCode}';
    default:
      return 'Network error. Please try again.';
  }
}
```

### 2. UI Error States
```dart
if (state.error != null) {
  return ErrorDisplayWidget(
    message: state.error!,
    onRetry: () => ref.read(provider.notifier).retry(),
  );
}
```

---

## 📱 Responsive Design

### MediaQuery Helper
```dart
extension ResponsiveExt on BuildContext {
  bool get isMobile => MediaQuery.of(this).size.width < 600;
  bool get isTablet => MediaQuery.of(this).size.width >= 600 && < 1200;
  bool get isDesktop => MediaQuery.of(this).size.width >= 1200;
}

// Usage
if (context.isMobile) {
  return MobileLayout();
} else {
  return DesktopLayout();
}
```

---

## 🎯 Code Quality Checklist

### Before Commit
- [ ] `flutter analyze` - No errors
- [ ] `flutter test` - All tests pass
- [ ] `flutter format .` - Code formatted
- [ ] No `print()` statements (use `debugPrint`)
- [ ] No hardcoded strings (use `AppStrings`)
- [ ] All TODOs tracked in Jira/GitHub Issues

### Before PR
- [ ] Feature tested on iOS + Android
- [ ] Dark mode works
- [ ] Loading/Error states handled
- [ ] Accessibility labels added
- [ ] Performance profiled (no jank)
- [ ] Security review (no secrets exposed)

---

**Diese Architektur ist production-ready und skalierbar für ein Team von 5-10 Entwicklern!**

