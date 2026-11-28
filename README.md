# 💸 Ambag

> *"Ambag"* (Filipino) - to chip in, to contribute your share.

**Ambag** is a Flutter app that makes splitting shared expenses among friends, roommates, students and families **fair, accurate and transparent**. Unlike a basic bill-splitting calculator, Ambag lets you choose *how* each entry is divided.

## ✨ Features

| Feature | Description |
|---|---|
| **Entries & Expenses** | Group expenses under one entry (e.g. *"Dinner at XY Restau"* → Pasta, Chicken, Pizza). |
| **Friends list** | Save names once, then just tap to add them to any entry. |
| **3 split methods** | Pick the method *before* creating the entry (see below). |
| **Automatic summary** | See each person's total plus a per-expense breakdown. |
| **Exact centavos** | Shares always add up to the exact bill (no missing ₱0.01). |
| **Input validation** | Blocks empty names, invalid amounts, missing participants, invalid days. |
| **Copy summary** | One tap to copy the results and paste to your group chat. |
| **Offline** | Data is saved on your device. No account, no internet needed. |

## 🧮 Split Methods

### 1. Equal Split
Every expense is divided equally among the selected participants.

> Water ₱400 among 5 people → ₱80 each.

### 2. Item-based Split
Add individual items and choose who shared each one.

> 5 friends eat out. Friend #4 didn't eat the pasta, so the ₱400 pasta is split among 4 people (₱100 each) while chicken (₱350) and pizza (₱450) are split among all 5.

### 3. Days-based Split
Each expense is divided in proportion to the number of days each person stayed.

> Electricity ₱2,000. Four people stayed 30 days, Friend #4 stayed 8 days.
> Total = 128 person-days → ₱468.75 for each full-month person, ₱125.00 for Friend #4.

## 📱 How to use
1. Go to **Friends** and add the people you split with.
2. Go to **Entries** → **New entry** → choose a split method.
3. Name the entry, tick the participants (and enter days for Days-based).
4. Tap **Add expense** for each bill/item.
5. Scroll to **Summary** to see who pays what. Tap the copy icon to share.

## 🗂 Project Structure
```
lib/
├── main.dart                  # App entry point
├── models.dart                # Friend, Expense, Entry, SplitMethod
├── split_calculator.dart      # The 3 split algorithms (pure Dart, unit tested)
├── app_state.dart             # State management (Provider) + local storage
├── utils.dart                 # Peso/date formatting, icons
├── screens/
│   ├── home_screen.dart       # Entries + Friends tabs
│   ├── entry_form_screen.dart # Create/edit entry
│   └── entry_detail_screen.dart # Expenses + summary
└── widgets/
    └── dialogs.dart           # Add friend, add/edit expense, confirm
test/
└── widget_test.dart           # Unit tests for the calculator
```

## 🛠 Prerequisites
- [Git](https://git-scm.com/downloads)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.22+ recommended, includes Dart 3)
- One of these to run the app:
  - **Chrome** (easiest - no setup), or
  - **Android Studio** + Android SDK + an emulator (or your own phone with USB debugging)
- An editor: [VS Code](https://code.visualstudio.com/) with the *Flutter* extension, or Android Studio

Check everything with:
```bash
flutter doctor
```

## 🚀 Run Locally
```bash
git clone https://github.com/<your-username>/ambag.git
cd ambag

# Generate the android/ios/web/etc. platform folders (first time only)
flutter create . --project-name ambag

flutter pub get
flutter test          # optional: run unit tests
flutter run           # pick a device when asked
# or: flutter run -d chrome
```

## 🧪 Tests
```bash
flutter test
```

## 🔒 Scope & Limitations
**Scope:** entry & expense management, user (friend) management, equal / item-based / days-based split, automatic calculation and summary, input validation.

**Limitations:** manual data entry; no online payment processing; results depend on the information the user provides.


## 📄 License
MIT (or whichever your school/org requires).
