# CareLink - Digital Wellbeing & Mental Health App

CareLink is a comprehensive mobile application designed to support mental health and digital wellbeing. Built for a hackathon with a focus on offline-first functionality, the app provides users with tools to track their mental health, build healthy habits, and maintain digital wellness.

## Features

### 🎯 Core Features
- **Dashboard**: Overview of daily stats, mood, habits, and quick actions
- **Habit Tracking**: Create and monitor daily wellness habits with progress visualization
- **Mood Journal**: Track daily moods with emojis, ratings, and reflection notes
- **Self-Assessment**: Mental health questionnaires for stress, mood, sleep, and anxiety
- **Guided Exercises**: Library of meditation, breathing, mindfulness, and relaxation exercises
- **Screen Time Management**: Monitor device usage and digital detox features
- **Community Board**: Share experiences and support others in the wellness journey
- **Analytics**: Comprehensive insights with charts, trends, and personalized recommendations

### 📱 Technical Features
- **PostgreSQL Database**: Robust relational database for data persistence
- **Cross-Platform**: Built with Flutter for iOS and Android
- **Material Design**: Beautiful, intuitive user interface
- **Local Notifications**: Habit reminders and mood check-ins
- **Data Visualization**: Charts and graphs for tracking progress
- **Enterprise-Ready**: PostgreSQL backend for scalability and reliability

## Project Structure

```
carelink_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── models.dart              # Data models
│   ├── services/
│   │   ├── database_service.dart    # SQLite database operations
│   │   └── notification_service.dart # Local notifications
│   └── screens/
│       ├── splash_screen.dart       # App launch screen
│       ├── onboarding_screen.dart   # User registration
│       ├── home_screen.dart         # Main navigation
│       ├── dashboard_screen.dart    # Overview dashboard
│       ├── habits_screen.dart       # Habit tracking
│       ├── mood_journal_screen.dart # Mood tracking
│       ├── assessment_screen.dart   # Mental health assessments
│       ├── guided_exercises_screen.dart # Meditation & exercises
│       ├── screen_time_screen.dart  # Digital wellness
│       ├── community_screen.dart    # Social features
│       └── analytics_screen.dart    # Data insights
├── pubspec.yaml                     # Dependencies and configuration
└── README.md                        # This file
```

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- PostgreSQL Database Server
- Android Studio / VS Code
- Android/iOS device or simulator

### Installation

1. **Set up PostgreSQL Database**
   ```bash
   # Install PostgreSQL and create the database
   psql -U postgres
   CREATE DATABASE "CareLink";
   \q
   
   # Run the setup script
   psql -U postgres -d CareLink -f database/setup.sql
   ```

2. **Configure Database Connection**
   - Update `lib/config/database_config.dart` with your PostgreSQL credentials
   - Ensure PostgreSQL is running on your system

3. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd carelink_app
   ```

4. **Install dependencies**
   ```bash
   flutter pub get
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

### Dependencies

- **flutter**: Cross-platform framework
- **postgres**: PostgreSQL database connector
- **fl_chart**: Beautiful charts and graphs
- **provider**: State management
- **flutter_local_notifications**: Local notifications
- **intl**: Internationalization and date formatting
- **shared_preferences**: Simple data persistence
- **http**: HTTP client for API calls

## App Flow

1. **Splash Screen**: App initialization and user check
2. **Onboarding**: New user registration and goal setting
3. **Main Navigation**: Bottom tab navigation between core features
4. **Dashboard**: Central hub with overview and quick actions
5. **Feature Screens**: Dedicated screens for each wellness feature

## Data Models

- **User**: Profile information and preferences
- **MoodEntry**: Daily mood tracking with ratings and notes
- **Habit**: Habit definitions with categories and targets
- **Assessment**: Mental health questionnaire responses
- **ScreenTimeLog**: Device usage tracking
- **CommunityPost**: User posts and community interactions

## Database Schema

The app uses PostgreSQL with the following tables:
- `users` - User profiles and settings
- `mood_entries` - Daily mood logs with ratings and notes
- `habits` - Habit definitions and tracking with streaks
- `assessments` - Mental health assessment results and recommendations
- `screen_time_logs` - Digital usage tracking per app
- `community_posts` - Community posts and interactions

### Key PostgreSQL Features Used:
- **JSONB**: For storing flexible assessment responses
- **Arrays**: For user goals and recommendations
- **Constraints**: Data validation and integrity
- **Indexes**: Optimized query performance
- **Foreign Keys**: Referential integrity
- **Timestamps**: Automatic timestamping

## PostgreSQL Architecture

- Robust relational database with ACID compliance
- Scalable for enterprise deployment
- Advanced data types (JSONB, Arrays, Timestamps)
- Optimized with indexes for fast queries
- Built-in data integrity and validation
- Ready for cloud deployment and scaling

## Contributing

This project was built for a hackathon focusing on mental health and digital wellbeing. The codebase is designed to be extensible and maintainable for future enhancements.

## License

This project is created for educational and hackathon purposes.

## Acknowledgments

- Flutter team for the excellent framework
- Mental health organizations for guidance on best practices
- The developer community for inspiration and resources

---

**Built with ❤️ for mental health and digital wellbeing**