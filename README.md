# NexPredictor 🎓🔍

NexPredictor is a modern, feature-rich college cutoff and admission predictor application built using **Flutter**. It helps students who have taken various entrance exams (such as KCET, COMEDK, EAMCET, JEE, NEET) predict their admission chances in colleges and branches based on their ranks, categories, and quotas.

## ✨ Features

- **Academic Profile Setup**: Input your entrance exam, merit rank, gender, reservation category, and regional quotas (rural, local medium, etc.).
- **Smart Admission Prediction**: Computes the probability of admission into various branches and colleges using historical cutoff data.
- **Interactive Dashboard**:
  - Filter colleges by **state**, **degree**, **branch type**, **course duration**, and **placement packages**.
  - Sort predictions by closing ranks or average packages.
  - Search by college name or branch.
- **College Comparison**: Select and compare up to 3 colleges side-by-side on placement records, tuition fees, location, and cutoffs.
- **PDF Export**: Export your list of predicted colleges as a professionally formatted PDF report for offline reference.
- **Modern UI/UX**: Designed using Material 3, responsive layout guidelines (ScreenUtil), sleek animations, and dark/light accents.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **State/Layout Management**: Flutter ScreenUtil for responsive desktop and mobile views
- **Storage/State Persistence**: SharedPreferences for session tracking
- **PDF Generation**: `pdf` and `printing` packages
- **Icons**: FontAwesome and Cupertino Icons

## 🚀 Getting Started

### Prerequisites

Ensure you have the Flutter SDK installed on your system.

```bash
flutter doctor
```

### Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/your-username/nexpredictor.git
   cd nexpredictor
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```
