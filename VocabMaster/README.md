# VocabMaster - iOS English Vocabulary Learning App

<div align="center">
  <img src="https://img.shields.io/badge/iOS-17.0+-blue.svg" alt="iOS 17.0+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/SwiftUI-3.0-green.svg" alt="SwiftUI 3.0">
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License MIT">
</div>

## 📖 Overview

VocabMaster is a powerful iOS application designed to help users learn English vocabulary effectively. It combines modern iOS technologies with proven learning techniques like spaced repetition (SM-2 algorithm) to provide an engaging and efficient learning experience.

## ✨ Features

### Core Functionality
- **📚 Word Book Management**: Create and organize multiple word books with custom colors
- **🎯 Smart Word Cards**: Display word pronunciation (IPA), definitions, examples, and audio
- **🔍 Auto-Fetch**: Automatically retrieve word information from free dictionary API
- **📸 Camera OCR**: Scan text from images to extract and add new words
- **🧠 Quiz System**: Multiple quiz types (Multiple Choice, Spelling, Listening)
- **⏰ Spaced Repetition**: SM-2 algorithm for optimal review scheduling
- **🔔 Daily Reminders**: Local notifications for daily learning and review alerts
- **📊 Statistics**: Track learning progress with detailed statistics
- **💾 Import/Export**: Export word books to CSV format

### Technical Features
- **Core Data**: Local persistence with iCloud sync capability
- **Vision Framework**: High-accuracy OCR text recognition
- **AVSpeechSynthesizer**: Built-in text-to-speech for pronunciation
- **SwiftUI**: Modern, responsive user interface
- **MVVM Architecture**: Clean, maintainable code structure

## 🏗️ Architecture

```
VocabMaster/
├── App/
│   └── VocabMasterApp.swift          # App entry point
├── Models/
│   ├── PersistenceController.swift   # Core Data stack
│   ├── Word+Extensions.swift         # Word entity extensions
│   ├── Book+Extensions.swift         # Book entity extensions
│   └── VocabMaster.xcdatamodeld/     # Core Data model
├── Views/
│   ├── ContentView.swift             # Main tab view
│   ├── BooksView.swift               # Word books list
│   ├── WordListView.swift            # Words in a book
│   ├── WordDetailView.swift          # Word detail card
│   ├── ReviewView.swift              # Review dashboard
│   ├── QuizView.swift                # Quiz interface
│   ├── CameraView.swift              # OCR camera
│   ├── StatsView.swift               # Statistics
│   └── SettingsView.swift            # Settings
├── Services/
│   ├── DictionaryService.swift       # Free Dictionary API
│   ├── OCRService.swift              # Vision OCR
│   ├── TTSService.swift              # Text-to-speech
│   └── NotificationManager.swift     # Local notifications
├── Utils/
└── Resources/
    ├── Assets.xcassets/
    └── Info.plist
```

## 🚀 Getting Started

### Requirements
- iOS 17.0 or later
- Xcode 15.0 or later
- Swift 5.9 or later

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/VocabMaster.git
cd VocabMaster
```

2. Open the project in Xcode:
```bash
open VocabMaster.xcodeproj
```

3. Build and run the project (⌘+R)

### Permissions

The app requires the following permissions:
- **Camera**: For OCR text recognition
- **Photo Library**: To select images for text scanning
- **Notifications**: For daily reminders and review alerts

## 📱 Usage

### Creating a Word Book
1. Tap the "+" button in the Books tab
2. Enter a name and choose a color
3. Tap "Create"

### Adding Words Manually
1. Select a word book
2. Tap the "+" button
3. Enter the word
4. The app will automatically fetch pronunciation, definitions, and examples

### Scanning Words from Images
1. Go to the Camera tab
2. Take a photo or choose from library
3. The app will recognize text automatically
4. Select the words you want to add
5. Choose a book to add them to

### Reviewing Words
1. Go to the Review tab
2. Choose a quiz type (Multiple Choice, Spelling, or Listening)
3. Complete the quiz
4. The app will automatically schedule the next review based on your performance

### Viewing Statistics
- Navigate to the Stats tab to see:
  - Total words learned
  - Words due for review
  - Mastered words
  - Recent activity

## 🔧 Configuration

### Notifications
1. Go to Settings tab
2. Enable "Daily Reminder"
3. Set your preferred reminder time

### Data Management
- **Export**: Tap "Export Words (CSV)" in Settings to share your word books
- **Import**: Coming soon - Import words from CSV files

## 🌐 API

VocabMaster uses the [Free Dictionary API](https://dictionaryapi.dev) to fetch word information:
- No API key required
- Completely free
- Provides pronunciation, definitions, and examples
- Supports English language

## 📊 Core Data Model

### Entities

**Book**
- id (UUID)
- name (String)
- colorHex (String)
- createdAt (Date)
- words (Relationship to Word)

**Word**
- id (UUID)
- text (String)
- normalized (String)
- partOfSpeech (String)
- ipa (String)
- pronunciationAudioURL (String)
- chineseDefinitions ([String])
- examples ([[String: String]])
- tags ([String])
- createdAt (Date)
- lastReviewedAt (Date)
- ef (Double) - Easiness Factor
- repetition (Int32)
- interval (Int32)
- nextReviewAt (Date)
- source (String)
- isFavorite (Bool)
- notes (String)
- book (Relationship to Book)
- reviewRecords (Relationship to ReviewRecord)

**ReviewRecord**
- id (UUID)
- reviewedAt (Date)
- quality (Int32) - 0-5 scale
- quizType (String)
- timeSpent (Double)
- word (Relationship to Word)

## 🧠 SM-2 Algorithm

The app uses the SM-2 spaced repetition algorithm:

```swift
// Quality scale: 0-5
// 5: Perfect recall
// 4: Correct with hesitation
// 3: Difficult but correct
// 2: Incorrect but familiar
// 0-1: Complete blackout

if quality < 3:
    repetition = 0
    interval = 1
else:
    repetition += 1
    if repetition == 1: interval = 1
    if repetition == 2: interval = 6
    else: interval = round(interval * EF)

EF = EF + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02))
EF = max(EF, 1.3)
```

## 🎨 UI/UX Design

- **Color Scheme**: Clean and modern with customizable book colors
- **Typography**: Dynamic Type support for accessibility
- **Animations**: Smooth transitions and feedback
- **Dark Mode**: Full support for system appearance

## 🔮 Future Enhancements

- [ ] CloudKit sync across devices
- [ ] CSV import functionality
- [ ] Anki format export
- [ ] Multiple language support
- [ ] Audio pronunciation from API
- [ ] Word games and challenges
- [ ] Social features (share word books)
- [ ] Widget support
- [ ] Apple Watch companion app

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- [Free Dictionary API](https://dictionaryapi.dev) for providing free word data
- Apple's Vision framework for OCR capabilities
- SM-2 algorithm by Piotr Wozniak

## 📧 Contact

For questions or feedback, please open an issue on GitHub.

---

Built with ❤️ using Swift and SwiftUI
