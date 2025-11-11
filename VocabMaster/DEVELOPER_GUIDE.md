# VocabMaster Developer Guide

## Project Structure

```
VocabMaster/
├── VocabMaster/                      # Main app directory
│   ├── App/                          # Application entry point
│   │   └── VocabMasterApp.swift     # @main app struct
│   │
│   ├── Models/                       # Data models
│   │   ├── PersistenceController.swift    # Core Data stack
│   │   ├── Word+Extensions.swift          # Word entity helpers
│   │   ├── Book+Extensions.swift          # Book entity helpers
│   │   └── VocabMaster.xcdatamodeld/     # Core Data model
│   │
│   ├── Views/                        # SwiftUI views
│   │   ├── ContentView.swift        # Main TabView
│   │   ├── BooksView.swift          # Word books management
│   │   ├── WordListView.swift       # Words in a book
│   │   ├── WordDetailView.swift     # Word card details
│   │   ├── ReviewView.swift         # Review dashboard
│   │   ├── QuizView.swift           # Quiz interface
│   │   ├── CameraView.swift         # OCR camera
│   │   ├── StatsView.swift          # Statistics
│   │   └── SettingsView.swift       # App settings
│   │
│   ├── Services/                     # Business logic & APIs
│   │   ├── DictionaryService.swift  # Dictionary API client
│   │   ├── OCRService.swift         # Vision OCR wrapper
│   │   ├── TTSService.swift         # Text-to-speech
│   │   └── NotificationManager.swift # Local notifications
│   │
│   ├── Utils/                        # Helper utilities
│   │
│   └── Resources/                    # Assets & configs
│       ├── Assets.xcassets/         # Images & colors
│       └── Info.plist               # App configuration
│
├── README.md                         # Project overview
├── INSTALLATION.md                   # Setup instructions
├── DEVELOPER_GUIDE.md               # This file
└── LICENSE                           # MIT License
```

## Architecture Overview

VocabMaster follows the **MVVM (Model-View-ViewModel)** architectural pattern with SwiftUI:

### Data Flow
```
View → ViewModel → Service → Model → Core Data
  ↓                                      ↓
User Interaction              Persistent Storage
```

### Key Components

#### 1. Models (Core Data Entities)
- **Book**: Represents a collection of words
- **Word**: Individual vocabulary item with learning metadata
- **ReviewRecord**: History of user's quiz performance

#### 2. Views (SwiftUI)
- Declarative UI components
- Observe data changes via `@ObservedObject`, `@FetchRequest`
- Handle user interactions

#### 3. Services
- **DictionaryService**: Fetches word data from Free Dictionary API
- **OCRService**: Text recognition using Vision framework
- **TTSService**: Text-to-speech pronunciation
- **NotificationManager**: Schedule and manage local notifications

#### 4. Extensions
- Add computed properties and helper methods to Core Data entities
- Simplify common operations

## Core Data Schema

### Book Entity
```swift
class Book: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var name: String
    @NSManaged var createdAt: Date
    @NSManaged var colorHex: String?
    @NSManaged var words: Set<Word>?
}
```

### Word Entity
```swift
class Word: NSManagedObject {
    // Identification
    @NSManaged var id: UUID
    @NSManaged var text: String
    @NSManaged var normalized: String

    // Dictionary Data
    @NSManaged var partOfSpeech: String?
    @NSManaged var ipa: String?
    @NSManaged var pronunciationAudioURL: String?
    @NSManaged var chineseDefinitions: NSObject?  // [String]
    @NSManaged var examples: NSObject?            // [[String: String]]
    @NSManaged var tags: NSObject?                // [String]

    // Learning Metadata (SM-2 Algorithm)
    @NSManaged var ef: Double                     // Easiness Factor
    @NSManaged var repetition: Int32              // Number of successful reviews
    @NSManaged var interval: Int32                // Days until next review
    @NSManaged var nextReviewAt: Date?
    @NSManaged var lastReviewedAt: Date?

    // User Data
    @NSManaged var isFavorite: Bool
    @NSManaged var notes: String?
    @NSManaged var source: String?                // "manual", "ocr", "import"
    @NSManaged var createdAt: Date

    // Relationships
    @NSManaged var book: Book?
    @NSManaged var reviewRecords: Set<ReviewRecord>?
}
```

### ReviewRecord Entity
```swift
class ReviewRecord: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var reviewedAt: Date
    @NSManaged var quality: Int32          // 0-5 (SM-2 quality rating)
    @NSManaged var quizType: String?       // "multipleChoice", "spelling", "listening"
    @NSManaged var timeSpent: Double       // Seconds
    @NSManaged var word: Word?
}
```

## Key Algorithms

### SM-2 Spaced Repetition

Located in: `Word+Extensions.swift: updateReviewSchedule(quality:)`

```swift
func updateReviewSchedule(quality: Int) {
    let q = min(max(quality, 0), 5)

    if q < 3 {
        // Failed - reset to beginning
        repetition = 0
        interval = 1
    } else {
        // Successful - advance
        repetition += 1

        if repetition == 1 {
            interval = 1
        } else if repetition == 2 {
            interval = 6
        } else {
            interval = Int32(Double(interval) * ef)
        }
    }

    // Update Easiness Factor
    let newEF = ef + (0.1 - Double(5 - q) * (0.08 + Double(5 - q) * 0.02))
    ef = max(newEF, 1.3)

    // Schedule next review
    lastReviewedAt = Date()
    nextReviewAt = Calendar.current.date(byAdding: .day, value: Int(interval), to: Date())
}
```

### OCR Text Recognition

Located in: `OCRService.swift: recognizeText(in:)`

```swift
func recognizeText(in image: UIImage) async throws -> [RecognizedText] {
    let request = VNRecognizeTextRequest { request, error in
        // Process results
    }

    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    request.recognitionLanguages = ["en-US"]

    let handler = VNImageRequestHandler(cgImage: image.cgImage!, options: [:])
    try handler.perform([request])

    return results
}
```

## API Integration

### Free Dictionary API

**Base URL**: `https://api.dictionaryapi.dev/api/v2/entries/en/`

**Example Request**:
```
GET https://api.dictionaryapi.dev/api/v2/entries/en/example
```

**Response Structure**:
```json
[
  {
    "word": "example",
    "phonetic": "/ɪɡˈzæmpəl/",
    "phonetics": [
      {
        "text": "/ɪɡˈzæmpəl/",
        "audio": "https://api.dictionaryapi.dev/media/pronunciations/en/example-us.mp3"
      }
    ],
    "meanings": [
      {
        "partOfSpeech": "noun",
        "definitions": [
          {
            "definition": "A thing characteristic of its kind",
            "example": "It's a good example"
          }
        ]
      }
    ]
  }
]
```

## Testing Strategy

### Unit Tests (Recommended)
```swift
// Test SM-2 algorithm
func testSM2UpdateSchedule() {
    let word = createTestWord()
    word.updateReviewSchedule(quality: 5)
    XCTAssertEqual(word.repetition, 1)
    XCTAssertEqual(word.interval, 1)
}

// Test OCR service
func testOCRRecognition() async throws {
    let testImage = UIImage(named: "test-text")!
    let results = try await OCRService.shared.recognizeText(in: testImage)
    XCTAssertGreaterThan(results.count, 0)
}
```

### Integration Tests
```swift
// Test dictionary API
func testDictionaryFetch() async throws {
    let entry = try await DictionaryService.shared.fetchWordInfo(for: "test")
    XCTAssertEqual(entry.word, "test")
    XCTAssertNotNil(entry.phonetic)
}
```

### UI Tests
```swift
func testAddWordFlow() {
    let app = XCUIApplication()
    app.launch()

    // Navigate to Books
    app.tabBars.buttons["Books"].tap()

    // Create a book
    app.buttons["plus"].tap()
    app.textFields["Enter book name"].typeText("Test Book")
    app.buttons["Create"].tap()

    // Add a word
    app.buttons["plus"].tap()
    app.textFields["Enter a word"].typeText("example")
    app.buttons["Add"].tap()

    // Verify word appears
    XCTAssertTrue(app.staticTexts["example"].exists)
}
```

## Performance Optimization

### Core Data Best Practices

1. **Use Batch Requests**
```swift
let batchDelete = NSBatchDeleteRequest(fetchRequest: fetchRequest)
try context.execute(batchDelete)
```

2. **Limit Fetch Results**
```swift
fetchRequest.fetchLimit = 100
fetchRequest.fetchBatchSize = 20
```

3. **Use Predicates Efficiently**
```swift
// Good - indexed
NSPredicate(format: "id == %@", uuid)

// Bad - slow
NSPredicate(format: "text CONTAINS[c] %@", searchText)
```

### Memory Management

1. **Release OCR results after processing**
2. **Dispose of TTS synthesizer when done**
3. **Cancel network requests on view disappear**

### Network Optimization

```swift
// Cache dictionary responses
class DictionaryService {
    private var cache: [String: DictionaryEntry] = [:]

    func fetchWordInfo(for word: String) async throws -> DictionaryEntry {
        if let cached = cache[word] {
            return cached
        }

        let entry = try await performRequest(word)
        cache[word] = entry
        return entry
    }
}
```

## Common Development Tasks

### Adding a New Quiz Type

1. Update `QuizType` enum in `ReviewView.swift`:
```swift
enum QuizType: CaseIterable {
    case multipleChoice
    case spelling
    case listening
    case newType  // Add here

    var title: String {
        case .newType: return "New Type"
    }
}
```

2. Implement quiz logic in `QuizView.swift`:
```swift
switch quizType {
case .newType:
    newTypeView(word: word)
}
```

### Adding a New Field to Word

1. Update Core Data model (`VocabMaster.xcdatamodeld`)
2. Add migration if needed
3. Update `Word+Extensions.swift` with helpers
4. Update relevant views to display/edit the field

### Customizing the Dictionary API

Replace `DictionaryService.swift` implementation:
```swift
private let baseURL = "https://your-api.com/"

func fetchWordInfo(for word: String) async throws -> DictionaryEntry {
    // Your custom API logic
}
```

## Debugging Tips

### Core Data Debugging

Enable SQL logging:
```swift
// In app arguments
-com.apple.CoreData.SQLDebug 1
```

### Network Debugging

Log all requests:
```swift
URLSession.shared.configuration.timeoutIntervalForRequest = 30
URLSession.shared.configuration.waitsForConnectivity = true
```

### View Debugging

Use SwiftUI inspectors:
```swift
Text("Debug")
    .onAppear { print("View appeared") }
    .onDisappear { print("View disappeared") }
```

## Code Style Guidelines

1. **Naming Conventions**
   - Types: PascalCase (e.g., `WordDetailView`)
   - Variables/Functions: camelCase (e.g., `fetchWordInfo`)
   - Constants: camelCase (e.g., `maxRetries`)

2. **SwiftUI Views**
   - Extract subviews when body gets complex
   - Use computed properties for view components
   - Keep views focused on UI, not business logic

3. **Error Handling**
   - Use custom error types
   - Provide user-friendly error messages
   - Log errors for debugging

4. **Comments**
   - Add doc comments to public APIs
   - Explain "why" not "what"
   - Keep comments up-to-date

## Deployment Checklist

- [ ] Update version number in Info.plist
- [ ] Test on multiple iOS versions
- [ ] Test on different device sizes
- [ ] Verify all permissions are requested
- [ ] Check App Store screenshots
- [ ] Update README with new features
- [ ] Create release notes
- [ ] Test import/export functionality
- [ ] Verify OCR on real device
- [ ] Test notifications
- [ ] Check memory usage

## Resources

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Core Data Guide](https://developer.apple.com/documentation/coredata)
- [Vision Framework](https://developer.apple.com/documentation/vision)
- [Free Dictionary API](https://dictionaryapi.dev)
- [SM-2 Algorithm](https://www.supermemo.com/en/archives1990-2015/english/ol/sm2)

## Getting Help

- Review the README.md for project overview
- Check INSTALLATION.md for setup issues
- Search existing GitHub issues
- Create a new issue with details

Happy coding!
