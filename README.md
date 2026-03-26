# 🧠 Task Management App (Flutter)

A clean and production-ready Task Management application built using Flutter. This project focuses on scalable architecture, smooth user experience, and robust state management.

---

## 🚀 Features

### ✅ Core Functionality
- Create, Read, Update, Delete (CRUD) tasks
- Each task includes:
  - Title
  - Description
  - Due Date
  - Status (To-Do, In Progress, Done)
  - Blocked By (task dependency)

---

### 🔗 Task Dependency (Blocked Logic)
- Tasks can depend on other tasks
- A task is visually disabled (greyed out) until its dependency is marked as **Done**
- Automatically updates when dependency is completed

---

### 🔍 Search & Filter
- Real-time task search by title
- Debounced input (300ms) for performance optimization
- Filter tasks by status

---

### 📝 Draft Persistence
- Form inputs are automatically saved
- If the user exits midway, data is restored on return
- Prevents accidental data loss

---

### ⏳ Smooth UX Handling
- Simulated 2-second delay for create/update operations
- Non-blocking UI with loading indicators
- Prevents duplicate submissions

---

### 🎨 UI/UX Highlights
- Modern Material 3 design
- Gradient header and clean layout
- Smooth animations and transitions
- Responsive and visually polished task cards

---

## 🛠 Tech Stack

| Layer            | Technology Used |
|------------------|----------------|
| Frontend         | Flutter (Dart) |
| State Management | Riverpod       |
| Local Database   | Hive           |
| Persistence      | SharedPreferences |

---

## 🧩 Architecture

The project follows a clean and modular structure:


lib/
├── models/ # Task model & enums
├── providers/ # State management (Riverpod)
├── screens/ # UI screens
├── widgets/ # Reusable UI components
└── main.dart # App entry point


---

## ⚙️ Setup Instructions

### 1. Clone the repository
```bash
git clone <your-repo-link>
cd task_manager_app
2. Install dependencies
flutter pub get
3. Run the app
flutter run

For web:

flutter run -d chrome

🎯 Track Selection

Track B: Mobile Specialist

Implemented using Flutter with local storage (Hive)
Focused heavily on UI/UX quality and state management
⭐ Stretch Goal Implemented

Debounced Search

Optimized search using a 300ms debounce
Prevents unnecessary rebuilds and improves performance
⚠️ Edge Cases Handled
Prevented circular task dependencies
Cleaned up dependencies when a task is deleted
Prevented self-blocking
Ensured safe async handling with mounted checks
Prevented duplicate submissions during loading
🤖 AI Usage Report

AI tools like ChatGPT were used to:

Accelerate UI development
Refine architecture decisions
Debug edge cases and improve robustness
Example Prompt:

"How to implement draft persistence in Flutter using SharedPreferences?"

Example Issue Faced:
AI suggested incorrect async handling for draft loading
Fixed by ensuring proper lifecycle usage with initState() and setState()
🎥 Demo Video

👉 https://drive.google.com/file/d/1-EO_jepeM-esIzkO_xUGGrkUhGLRn9J8/view?usp=drive_link

💡 Key Technical Decision

I chose Riverpod for state management due to its scalability and separation of concerns, and Hive for local storage because of its speed and simplicity for offline-first applications.

📌 Final Notes

This project was built with a focus on:

Clean code and modular structure
Real-world usability
Handling edge cases
Delivering a polished user experience

Thank you for reviewing my submission!


---

# 🔥 What This README Does (Important)

### It shows:
- ✅ You understand architecture  
- ✅ You care about UX  
- ✅ You handle edge cases  
- ✅ You use tools intelligently  

---

# 🚀 FINAL STEP

Before submitting:

### 👉 Replace:
```md
git clone https://github.com/shafiqahmed-786/task-manager-flutter
👉 https://drive.google.com/file/d/1-EO_jepeM-esIzkO_xUGGrkUhGLRn9J8/view?usp=drive_link