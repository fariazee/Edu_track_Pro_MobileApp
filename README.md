# EduPredict Mobile App (Flutter)

AI-powered educational analytics mobile app connected to the EduPredict Django backend.

## Features

### Student Portal
- Quick exam score prediction (study hours)
- Full exam score prediction (attendance, sleep, activities)
- Student attendance lookup & charts
- Feedback submission

### Analyst Portal
- Dropout risk prediction
- Student demographics charts
- Course attendance analytics
- ML attendance predictions

## Prerequisites

1. **Flutter SDK** 3.2+
2. **Django backend** running at `http://127.0.0.1:8000`

## Setup

### 1. Start Django Backend

```bash
cd myfirstpro
python manage.py runserver 0.0.0.0:8000
```

The mobile API is available at `/api/` endpoints.

### 2. Run Flutter App

```bash
cd edupredict_mobile
flutter pub get
flutter run
```

## API Base URL

Edit `lib/config/api_config.dart` if needed:

| Platform | Default URL |
|----------|-------------|
| Android Emulator | `http://10.0.2.2:8000` |
| iOS Simulator / Desktop | `http://127.0.0.1:8000` |
| Physical Device | Your PC's LAN IP, e.g. `http://192.168.1.5:8000` |

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/login/` | POST | Sign in |
| `/api/signup/` | POST | Create account |
| `/api/predict/dropout/` | POST | Dropout prediction |
| `/api/predict/exam/` | POST | Exam score prediction |
| `/api/predict/short/` | POST | Quick score prediction |
| `/api/attendance/predictions/` | GET | ML attendance data |
| `/api/attendance/courses/` | GET | Course attendance |
| `/api/attendance/student/` | GET | Student attendance |
| `/api/charts/student/` | GET | Student charts |
| `/api/demographics/` | GET | Demographics data |
| `/api/feedback/` | GET/POST | Feedback |

## Project Structure

```
lib/
├── config/          # API URL & theme
├── models/          # Data models
├── providers/       # Auth state (Provider)
├── screens/         # UI screens
│   ├── analyst/     # Analyst features
│   └── student/     # Student features
├── services/        # API calls
└── widgets/         # Reusable components
```
