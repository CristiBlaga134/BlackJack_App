# Authentication Setup Guide

## Current Status: Mock Authentication (TEMPORARY)

Your app is currently using a **temporary mock authentication system** that stores user data locally using SharedPreferences. This allows you to test the app immediately without setting up Firebase.

### What Works Now:
- ✅ User registration with username, email, and password
- ✅ User login
- ✅ User logout
- ✅ Player name displayed in home screen ("Welcome, [username]")
- ✅ Player name displayed in game screen
- ✅ Persistent login (stays logged in after app restart)

### How to Test:
1. Run the app: `flutter run`
2. You'll see a login/register screen
3. Click "Don't have an account? Register"
4. Enter a username, email, and password
5. Click "Register"
6. You'll be taken to the home screen with your username displayed
7. Play the game and see your username instead of "Player"

---

## Upgrading to Real Firebase (FUTURE)

When you're ready to use real Firebase authentication and cloud database, follow these steps:

### Step 1: Install Firebase CLI Tools

**Option A - PowerShell with Execution Policy Fix:**
```powershell
# Run PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then install
npm install -g firebase-tools
```

**Option B - Using Command Prompt (cmd):**
```cmd
npm install -g firebase-tools
```

### Step 2: Setup Firebase

```bash
# Login to Firebase
firebase login

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your app
cd blackjack_app
flutterfire configure
```

This will:
- Create or select a Firebase project
- Generate the correct `firebase_options.dart` file
- Configure Firebase for Android, iOS, Web, etc.

### Step 3: Enable Services in Firebase Console

1. Go to https://console.firebase.google.com
2. Select your project
3. **Enable Authentication:**
   - Click "Authentication" → "Get Started"
   - Click "Sign-in method" tab
   - Enable "Email/Password"

4. **Enable Firestore Database:**
   - Click "Firestore Database" → "Create database"
   - Select "Start in test mode" (you can change this later)
   - Choose a location

### Step 4: Update Code to Use Firebase

Once Firebase is configured, make these changes:

#### 1. Update `lib/main.dart`:
```dart
// Uncomment these lines:
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Uncomment this:
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BlackjackApp());
}

// Replace MockAuthWrapper with:
home: StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasData) {
      return const HomeScreen();
    }
    return const AuthScreen();
  },
),
```

#### 2. Update `lib/screens/auth_screen.dart`:
```dart
// Change:
import '../services/mock_auth_service.dart';
final MockAuthService _authService = MockAuthService();

// To:
import '../services/auth_service.dart';
final AuthService _authService = AuthService();

// Remove the manual navigation - Firebase handles it automatically
// Remove this:
if (mounted) {
  Navigator.of(context).pushReplacementNamed('/home');
}
```

#### 3. Update `lib/screens/home_screen.dart`:
```dart
// Change:
import '../services/mock_auth_service.dart';
final MockAuthService _authService = MockAuthService();
final userId = _authService.currentUserId;

// To:
import '../services/auth_service.dart';
final AuthService _authService = AuthService();
final user = _authService.currentUser;
if (user != null) {
  final userData = await _authService.getUserData(user.uid);
  // ...
}

// Remove the manual navigation - Firebase handles it automatically
// Remove this:
if (mounted) {
  Navigator.of(context).pushReplacementNamed('/auth');
}
```

#### 4. Update `lib/screens/game_screen.dart`:
```dart
// Change:
import '../services/mock_auth_service.dart';
final MockAuthService _authService = MockAuthService();
final userId = _authService.currentUserId;

// To:
import '../services/auth_service.dart';
final AuthService _authService = AuthService();
final user = _authService.currentUser;
if (user != null) {
  final userData = await _authService.getUserData(user.uid);
  // ...
}
```

#### 5. Delete Mock Auth Service (optional):
```bash
rm lib/services/mock_auth_service.dart
```

### Step 5: Test Firebase

```bash
flutter clean
flutter pub get
flutter run
```

---

## Troubleshooting

### Issue: PowerShell Execution Policy Error
**Solution:** Run PowerShell as Administrator and execute:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Issue: App crashes on startup after enabling Firebase
**Solution:** Make sure you ran `flutterfire configure` and the `firebase_options.dart` file was generated with real values (not YOUR_API_KEY placeholders).

### Issue: Build errors after switching to Firebase
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

---

## Benefits of Upgrading to Firebase

- **Cloud Storage:** User data stored in the cloud, accessible from any device
- **Security:** Professional authentication and security features
- **Scalability:** Can handle millions of users
- **Real-time Sync:** Data syncs across devices in real-time
- **Additional Features:** Can add more features like password reset, email verification, social login, etc.

---

## Current Mock Auth Limitations

- ⚠️ Data is only stored locally (doesn't sync between devices)
- ⚠️ No password recovery
- ⚠️ No email verification
- ⚠️ Simple validation only
- ⚠️ Not suitable for production

The mock auth is perfect for testing and development, but you should upgrade to Firebase before releasing your app to users!
