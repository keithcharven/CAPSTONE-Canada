# X9. Student Feedback / Evaluation Form

**Name:** Keith Charven S. Canada  
**Workstation Number:** [Insert Workstation Number]  
**Course:** CSIT284 — Mobile Application Development  

## Project Description
The **Student Feedback / Evaluation Form** is a Flutter mobile application that lets students submit anonymous star ratings and written feedback for faculty members and view live average ratings. Designed without login friction or admin dashboards, the app focuses on fast submission and transparent raw rating summaries backed by Firebase Realtime Database.

## Implemented Features
* **Teacher Directory (`TeacherListScreen`)**: Displays 10 seeded faculty members with live average ratings, review counts, real-time search by name/subject, and sorting (`A–Z`, `Highest Rated`, `Most Reviewed`).
* **Teacher Detail & Rating Breakdown (`TeacherDetailScreen`)**: Shows the teacher's raw average rating, a 5-star to 1-star distribution breakdown, and all anonymous student comments with submission dates.
* **Anonymous Evaluation Form (`EvaluationFormScreen`)**: Interactive 1–5 star selector with rating labels, validated comment field (5–300 characters), and support for both submitting new evaluations and editing existing ones.
* **Full Firebase CRUD**: Real-time `GET`, `POST`, `PATCH`, and `DELETE` operations connected to Firebase Realtime Database via the `http` package, with confirmation dialogs, pull-to-refresh, and offline retry handling.

## Project Structure
```text
lib/
├── models/
│   ├── evaluation.dart          # Evaluation model and JSON serialization
│   └── teacher.dart             # Teacher model and 10 seeded faculty entries
├── screens/
│   ├── evaluation_form_screen.dart  # Create & edit anonymous evaluation form
│   ├── teacher_detail_screen.dart   # Star breakdown and teacher review feed
│   └── teacher_list_screen.dart     # Directory with search, sort, and live averages
├── services/
│   └── evaluation_service.dart  # Firebase Realtime Database REST CRUD service
├── widgets/
│   ├── evaluation_card.dart     # Review card with stars, date, edit & delete actions
│   └── teacher_card.dart        # Teacher list tile with avatar and rating badge
└── main.dart                    # App entry point and Material 3 theme