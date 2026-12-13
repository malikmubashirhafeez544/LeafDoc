<<<<<<< HEAD
# LeafDoc: Crop Disease Detector

**Course:** Mobile Application Development (MAD)  
**Assignment:** Assignment 1  
**Group Name:** Team LeafDoc

## Group Members

| Name | Registration ID |
|---|---|
| Shumaila Yaseen | B24S0349CS004 |
| Mubashir Hafeez | B24S0825CS031 |
| Daud Zia | B24S0564CS014 |
| Nadir Khan | B22F0864AI007 |

## Project Description
LeafDoc is a mobile application designed to help small-scale farmers, home gardeners, and nursery workers identify plant diseases through leaf images.

Users can take a picture of a plant leaf using their phone camera or select an image from the gallery. The application analyzes the image using a deep learning model and predicts the possible plant disease. It also displays a confidence score and provides basic treatment suggestions.

The application will initially support tomato, potato, and pepper plants. It will also allow users to save previous scan results and view their scanning history.

LeafDoc is planned as an offline Android application. It will use a MobileNetV2 model trained on the PlantVillage dataset and converted into TensorFlow Lite format to perform disease detection directly on the device.

## Planned Features

### Must Have Features
- Capture a leaf image using the mobile camera.
- Select a leaf image from the phone gallery.
- Detect plant diseases using an on-device machine learning model.
- Display the predicted disease name and confidence score.
- Provide basic treatment suggestions.
- Save scan results in the application.
- View previous scan records.
- Edit and delete saved scan records.
- Search scans by crop or disease name.
- Filter scans by crop and sort them by date.

### Should Have Features
- Statistics screen showing the number of scans for each disease.
- View statistics for the last 7 days, 30 days, and all recorded scans.

### Could Have Features
- Urdu language support for treatment suggestions.
- Adjustable confidence threshold.
- Option to clear all scan history.
- Export scan history as a CSV file.
- Optional cloud backup.

## Application Screens

The application is planned to include the following seven screens:

1. Home / Scan History
2. Scan Leaf
3. Detection Result
4. Scan Details
5. Edit Scan
6. Statistics
7. Settings

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application framework |
| Dart | Programming language |
| Material 3 | User interface design |
| SQLite (sqflite) | Local database and scan history |
| image_picker | Camera and gallery image selection |
| TensorFlow Lite | On-device disease detection |
| MobileNetV2 | Deep learning model |
| PlantVillage | Training dataset |
| Android Studio | Development environment |
| VS Code | Code editor |
| Git and GitHub | Version control and project collaboration |
| Figma | UI design and wireframes |

## Setup Instructions

Follow these steps to set up and run the project:

### 1. Install Flutter

Download and install Flutter using the official documentation:

https://docs.flutter.dev/get-started/install

### 2. Configure Flutter

Open the terminal and run:

```bash
flutter doctor
```

Resolve any required setup issues, including Android SDK and emulator configuration.

### 3. Clone the Repository

Clone the project from GitHub:

```bash
git clone https://github.com/ShumailaYaseen/Leafdoc.git
```

Move into the project directory:

```bash
cd leafdoc
```

### 4. Install Dependencies

Run the following command:

```bash
flutter pub get
```

### 5. Run the Application

Start an Android emulator or connect an Android phone with USB debugging enabled.

Then execute:

```bash
flutter run
```

## Screens Implemented (Assignment 2)

All seven screens from the Assignment 1 wireframes, using dummy data held in memory (no database, no AI model yet).

| # | Screen | File |
|---|---|---|
| S1 | Home / Scan History (search, crop chips, sort, empty state) | `lib/screens/home_screen.dart` |
| S2 | Scan Leaf (camera placeholder, Capture, Gallery) | `lib/screens/scan_screen.dart` |
| S3 | Detection Result (confidence bar, advice, low-confidence state) | `lib/screens/result_screen.dart` |
| S4 | Scan Detail (Edit, Delete with confirmation) | `lib/screens/detail_screen.dart` |
| S5 | Edit Scan (crop name and note, validation) | `lib/screens/edit_screen.dart` |
| S6 | Statistics (period chips, bar chart) | `lib/screens/statistics_screen.dart` |
| S7 | Settings (threshold slider, clear history, about, disclaimer) | `lib/screens/settings_screen.dart` |

Navigation: bottom tabs (Home, Stats, Settings) in `lib/screens/main_shell.dart`; Scan, Result, Detail and Edit are stack screens.

### Demo notes
- The fake classifier cycles through three sample results each time you capture or pick a photo: Tomato Early Blight 96%, Tomato Early Blight 45% (shows "Not sure - please retake the photo."), Potato Late Blight 91%.
- Changes (save, edit, delete, clear history) live in memory and reset when the app restarts.

### Reusable components (`lib/widgets/`)
`CustomAppBar` (all screens), `CustomButton` (S2-S5, S7 and empty state), `LeafCard` / `ScanCard`, `ConfidenceBar` (S3, S4), `AdviceCard` (S3, S4), `CustomTextField` (S5), `ConfirmationDialog` (S4, S7), `EmptyState` (S1), `ChoiceChipRow` (S1, S6), `StatBar` (S6), `PhotoPlaceholder` (S1-S4).

## Repository Structure

```text
leafdoc/
├── docs/                  report, wireframes, diagrams, screenshots
├── lib/
│   ├── main.dart
│   ├── theme/             app_colors, app_text_styles, app_theme
│   ├── screens/           the seven screens + main_shell (tab bar)
│   ├── widgets/           reusable components
│   ├── models/            scan_model
│   └── data/              dummy_scans, scan_store (in-memory)
├── test/widget_test.dart
├── android/
├── pubspec.yaml
└── README.md
```

## Project Status

**Assignment 2 (UI and navigation):** all seven screens, navigation and reusable widgets built with dummy data.

Next: Assignment 3 adds SQLite storage, camera/gallery (image_picker) and the TensorFlow Lite classifier.

## Repository Link

https://github.com/ShumailaYaseen/Leafdoc
=======
# LeafDoc – Plant Disease Detection App

## Description
LeafDoc is a Flutter-based mobile application
frontend designed for plant disease detection.

## Features
- Home screen
- Camera and gallery image selection
- Scan and result screens
- Statistics
- Settings
- Reusable UI components

## Technologies
- Flutter
- Dart
- Android Studio
- VS Code

## How to Run
1. Install Flutter.
2. Clone this repository.
3. Run flutter pub get.
4. Run flutter run.

## Developer
Mubashir Hafeez
>>>>>>> origin/main
