# Student Feedback / Evaluation Form (Project X9)

## Project Overview
Academic institutions often struggle to gather honest, timely student feedback because traditional paper forms are slow to tabulate and login-gated portals discourage candid responses. 

The **Student Feedback / Evaluation Form** is a Flutter mobile application built for **students** to submit anonymous star ratings and written feedback for faculty members and view live average ratings. By removing login friction and complex administrative dashboards, the system focuses on rapid feedback submission and public rating transparency backed by Firebase Realtime Database.

## Project Objectives
* Provide an authentication-free, anonymous interface for students to evaluate faculty members using a 1–5 star scale and written comments.
* Persist evaluation records in the cloud with full Create, Read, Update, and Delete (CRUD) capabilities using Firebase Realtime Database.
* Dynamically calculate and display live average ratings, review counts, and 5-star to 1-star rating breakdowns per faculty member.
* Apply Object-Oriented Software Design (OOSD) principles and layered architecture to keep UI, business/network logic, and data models cleanly separated.

## Student Information
* **Full Name:** Keith Charven S. Canada
* **Course:** Bachelor of Science in Information Technology (BSIT) — CSIT284 (Platform-based Development 3 (Mobile))
* **Year and Section:** 4th year - G02
* **Workstation Number:** W09

## Features
* **Teacher Directory & Live Averages:** Displays 10 seeded faculty members with dynamically computed average ratings and total review counts.
* **Real-Time Search & Sorting:** Filter teachers by name or subject, and sort results by **A–Z**, **Highest Rated**, or **Most Reviewed**.
* **Star Rating Breakdown:** Visual 5-star to 1-star distribution bars and raw average score header on each teacher's detail screen.
* **Anonymous Evaluation Submission (Create):** Interactive 1–5 star selector with descriptive labels (*Poor* to *Excellent*), 5–300 character comment validation, and anonymous submission.
* **Review Management (Read, Update, Delete):** View timestamped anonymous feedback sorted from newest to oldest, edit existing evaluations, and delete reviews with a confirmation dialog.
* **Resilient UX & Error Handling:** Pull-to-refresh support, loading indicators, keyboard-safe scrollable forms, and offline error recovery with a **Retry** button.

## Technologies Used
* **Framework & Language:** Flutter, Dart
* **UI Design System:** Material 3
* **Backend / Cloud Database:** Firebase Realtime Database (REST API)
* **Networking:** `http` package (Dart)
* **Version Control & Collaboration:** Git, GitHub
* **Development Tools:** Visual Studio Code, Android Emulator (Pixel 8)

## Software Design

### System & Layered Architecture
The application follows a **3-Layer Architecture** that separates user interface rendering, backend communication, and data representation:

1. **Presentation Layer (`screens/`, `widgets/`):** Manages UI state, user interaction, form validation, and screen navigation (`TeacherListScreen` → `TeacherDetailScreen` → `EvaluationFormScreen`).
2. **Service Layer (`services/`):** Centralizes all Firebase Realtime Database REST API calls (`GET`, `POST`, `PATCH`, `DELETE`) and JSON serialization/deserialization inside `EvaluationService`.
3. **Data / Model Layer (`models/`):** Defines strongly typed domain entities (`Teacher`, `Evaluation`) and seeded faculty data.

```mermaid
flowchart LR
    subgraph Presentation["Presentation Layer (UI)"]
        TLS[TeacherListScreen]
        TDS[TeacherDetailScreen]
        EFS[EvaluationFormScreen]
        TC[TeacherCard]
        EC[EvaluationCard]
        TLS --> TC
        TDS --> EC
        TLS --> TDS
        TDS --> EFS
    end

    subgraph Service["Service Layer"]
        ES[EvaluationService]
    end

    subgraph Data["Model Layer"]
        T[Teacher Model]
        E[Evaluation Model]
    end

    subgraph Cloud["Cloud Backend"]
        RTDB[(Firebase Realtime Database)]
    end

    TLS --> ES
    TDS --> ES
    EFS --> ES
    ES --> E
    TLS --> T
    ES <-->|HTTPS JSON REST API| RTDB
```

### Class Design
```mermaid
classDiagram
    class Teacher {
        +String id
        +String name
        +String subject
        +double averageRating
    }

    class Evaluation {
        +String id
        +String teacherId
        +int rating
        +String comment
        +DateTime createdAt
        +Evaluation.fromJson(String id, Map~String, dynamic~ json)
        +Map~String, dynamic~ toJson()
    }

    class EvaluationService {
        -String _baseUrl
        +Future~List~Evaluation~~ fetchEvaluations()
        +Future~Evaluation~ addEvaluation(String teacherId, int rating, String comment)
        +Future~void~ updateEvaluation(String evaluationId, int rating, String comment)
        +Future~void~ deleteEvaluation(String evaluationId)
    }

    class TeacherListScreen {
        +createState()
    }

    class TeacherDetailScreen {
        +Teacher teacher
        +createState()
    }

    class EvaluationFormScreen {
        +Teacher teacher
        +Evaluation? existingEvaluation
        +createState()
    }

    class TeacherCard {
        +Teacher teacher
        +double averageRating
        +int reviewCount
        +VoidCallback onTap
    }

    class EvaluationCard {
        +Evaluation evaluation
        +VoidCallback onEdit
        +VoidCallback onDelete
    }

    Teacher "1" -- "0..*" Evaluation : evaluated by
    TeacherListScreen --> EvaluationService : fetches all
    TeacherListScreen --> TeacherCard : renders
    TeacherDetailScreen --> EvaluationService : fetches / deletes
    TeacherDetailScreen --> EvaluationCard : renders
    EvaluationFormScreen --> EvaluationService : creates / updates
    EvaluationService --> Evaluation : parses & persists
```

### Object-Oriented Principles Applied
* **Encapsulation:** Internal state and sensitive implementation details—such as the Firebase endpoint (`_baseUrl`), form controllers (`_commentController`), and widget state classes (`_TeacherListScreenState`, `_TeacherDetailScreenState`, `_EvaluationFormScreenState`)—are declared private using Dart's leading underscore (`_`). External classes only interact through well-defined public methods and constructors.
* **Abstraction:** `EvaluationService` hides low-level HTTP mechanics (`Uri.https`, JSON encoding/decoding, HTTP status checks) behind clean domain methods (`fetchEvaluations`, `addEvaluation`, `updateEvaluation`, `deleteEvaluation`). Screens remain decoupled from network implementation details.
* **Inheritance & Polymorphism:** Every screen and custom component extends Flutter's `StatelessWidget` or `StatefulWidget` base classes, overriding `build()`, `initState()`, and `dispose()` so the framework can render and manage diverse UI components polymorphically.
* **Composition over Inheritance:** Complex screens are built by composing modular, single-responsibility widgets (`TeacherCard`, `EvaluationCard`) rather than creating deep widget inheritance trees.

### Design Patterns Utilized
* **Service / Repository Pattern:** `EvaluationService` acts as a single source of truth for all remote CRUD operations, preventing duplicate HTTP code across screens.
* **Factory Method Pattern:** `Evaluation.fromJson(id, json)` encapsulates object instantiation and null-safe parsing from raw Firebase JSON payloads.
* **Single Responsibility Principle (SRP):** Each file has one focused responsibility—data modeling (`models/`), network persistence (`services/`), reusable UI tiles (`widgets/`), or screen workflow orchestration (`screens/`).

### Project Structure
```text
capstone_canada/
├── lib/
│   ├── models/
│   │   ├── evaluation.dart            # Evaluation entity & JSON factory/serializer
│   │   └── teacher.dart               # Teacher entity & 10 seeded faculty records
│   ├── screens/
│   │   ├── evaluation_form_screen.dart # Create & edit evaluation form with validation
│   │   ├── teacher_detail_screen.dart  # Average score, star breakdown & review feed
│   │   └── teacher_list_screen.dart    # Main directory with search & sort controls
│   ├── services/
│   │   └── evaluation_service.dart    # Firebase Realtime Database REST CRUD service
│   ├── widgets/
│   │   ├── evaluation_card.dart       # Review display card with date, edit & delete
│   │   └── teacher_card.dart          # Teacher tile with avatar & rating badge
│   └── main.dart                      # App entry point & Material 3 configuration
├── screenshots/                       # Representative application screenshots
└── pubspec.yaml                       # Project metadata & dependencies (http)
```

### Firebase Realtime Database Schema
Endpoint: `evaluations.json`

```json
{
  "evaluations": {
    "-P7HLcDwC-rTLVurkG1f": {
      "comment": "great teacher",
      "createdAt": "2026-11-25T18:57:23.349",
      "rating": 4,
      "teacherId": "t1"
    }
  }
}
```

## Installation and Setup Instructions

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or higher)
* Android Studio / Android Emulator, physical device, or Chrome browser
* Internet connection (for Firebase Realtime Database access)

### Steps to Run
1. **Clone the repository:**
   ```bash
   git clone [https://github.com/keithcharven/CAPSTONE-Canada.git](https://github.com/keithcharven/CAPSTONE-Canada.git)
   cd CAPSTONE-Canada/capstone_canada
   ```
2. **Verify Firebase configuration (optional for custom database):**
   * The app is preconfigured to connect to the project's Firebase Realtime Database instance in `lib/services/evaluation_service.dart`.
   * If using your own Firebase project, create a Realtime Database in **Test Mode** (`".read": true`, `".write": true`) and update `_baseUrl` in `lib/services/evaluation_service.dart`.
3. **Install required dependencies:**
   ```bash
   flutter pub get
   ```
4. **Run the application:**
   ```bash
   flutter run
   ```

## Screenshots

| Teacher Directory (Search & Sort) | Teacher Detail & Star Breakdown |
| :---: | :---: |
| ![Teacher List Screen](capstone_canada/screenshots/teacher_list.png) | ![Teacher Detail Screen](capstone_canada/screenshots/teacher_detail.png) |

| Submit / Edit Evaluation Form | Delete Confirmation Dialog |
| :---: | :---: |
| ![Evaluation Form Screen](capstone_canada/screenshots/evaluation_form.png) | ![Delete Dialog](capstone_canada/screenshots/delete_dialog.png) |


## Known Limitations
* **Anonymous Access Without Ownership Tracking:** By project scope, there is no user authentication; consequently, any user can edit or delete any submitted review, and duplicate submissions from the same device are not blocked.
* **Static Faculty Directory:** The 10 teachers and their subjects are seeded locally in `lib/models/teacher.dart` rather than managed through an administrative panel.
* **Open Test-Mode Database Rules:** Firebase Realtime Database rules are configured for open read/write during academic evaluation and would need stricter rules before public production deployment.
* **No Offline Write Queue:** Viewing or submitting evaluations requires an active internet connection.

## Future Improvements
* **Anonymous Device/Session Tokens:** Allow users to edit or delete only their own reviews without requiring a full account login.
* **Dynamic Faculty & Event Management:** Move the faculty list into Firebase so administrators can add or archive teachers and school events dynamically.
* **Profanity & Spam Filtering:** Add client- or server-side moderation checks before saving written comments.
* **Analytics & Export:** Generate semester-based rating trend charts and exportable summary reports for department chairs.
