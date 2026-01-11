# 🔧 Quick Fix: Restart the App

## The Problem
The Supabase API key was updated, but the app is still using the old configuration because it was loaded at startup.

## The Solution
You need to **restart** the app (not just reload).

---

## Option 1: Hot Restart (Fastest)

In the Flutter terminal where Chrome is running:

1. Press `R` (capital R, not lowercase r)
2. Wait for the app to restart
3. Try signing up again

---

## Option 2: Stop and Restart

### Step 1: Stop the Chrome App
In the terminal running `flutter run -d chrome`:
1. Press `q` to quit
2. Wait for it to stop

### Step 2: Restart
Run this command:
```bash
flutter run -d chrome
```

---

## Option 3: Full Clean Restart (If above don't work)

```bash
# Stop all running Flutter processes
# Press Ctrl+C in both terminals

# Clean the project
flutter clean

# Get dependencies
flutter pub get

# Run on Chrome
flutter run -d chrome
```

---

## After Restart

1. You'll see the Login screen
2. Click "Sign Up"
3. Fill in your details
4. Click "Create Account"
5. **Should work now!** ✅

---

## Why This Happens

Supabase is initialized in `main.dart` when the app starts:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize(); // ← This reads the config
  runApp(const ProviderScope(child: MyApp()));
}
```

Hot reload (`r`) doesn't re-run `main()`, so it doesn't pick up the new API key.

Hot restart (`R`) re-runs `main()`, so it will use the updated configuration.

---

## Quick Test

After restarting, try this signup:
- **Garage Name**: Test Garage
- **Email**: test@example.com
- **Password**: test123456
- **Confirm**: test123456

Should work! ✅

---

**TL;DR**: Press `R` (capital R) in the Flutter Chrome terminal to restart the app!
