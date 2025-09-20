# CareLink - Digital Wellbeing Platform for India 🇮🇳

## Hackathon Project Overview

**CareLink** is a comprehensive digital wellbeing mobile application specifically designed for Indian users, providing mental health support, wellness tracking, and crisis intervention resources tailored to the Indian healthcare system.

## 🌟 Key Features

### 📱 Core Functionality
- **Self-Assessment Quizzes**: Evidence-based mental health screenings
- **Mood Journal**: Daily emotional tracking with insights
- **Habit Tracker**: Wellness goal monitoring
- **Guided Exercises**: Meditation, breathing, and mindfulness
- **Screen Time Management**: Digital wellbeing insights
- **Analytics Dashboard**: Comprehensive wellness overview
- **Community Board**: Anonymous peer support (coming soon)

### 🇮🇳 India-Specific Features
- **Localized Emergency Services**: 112 (Emergency), 100 (Police), 108 (Ambulance), 101 (Fire)
- **Indian Crisis Hotlines**: 
  - KIRAN (1800-599-0019) - National mental health helpline
  - Vandrevala Foundation (9999 666 555)
  - Sneha, Sumaitri, Aasra, iCall, and regional helplines
- **Location-Based Resources**: Support for major Indian cities (Delhi, Mumbai, Bangalore, Hyderabad, Chennai, Kolkata, Pune, Ahmedabad)
- **Indian Healthcare Integration**: AIIMS, NIMHANS, KEM Hospital, and local mental health centers
- **Therapist Directory**: Practo, BetterLYF, YourDOST integration with rupee pricing
- **Multi-language Support**: Hindi, English, and regional languages

## 🏗️ Technical Architecture

### Frontend
- **Framework**: Flutter (Cross-platform iOS/Android)
- **State Management**: Provider pattern
- **UI/UX**: Material Design with Indian cultural considerations
- **Permissions**: Location access, screen time tracking with user consent

### Backend
- **Database**: PostgreSQL (CareLink database)
- **Architecture**: JSONB support for flexible data structures
- **Health Standards**: Evidence-based clinical guidelines integration
- **Location Services**: Geolocated mental health resource discovery

### Security & Privacy
- User data encryption
- Secure database connections
- Privacy-first design
- Transparent permission requests

## 🚀 Getting Started

### Prerequisites

Before starting, ensure you have:
- ✅ **Flutter SDK** installed (version 3.0.0 or higher)
- ✅ **PostgreSQL** installed and running
- ✅ **Git** (to clone/download the project)
- ✅ **Chrome browser** (for web testing)

### Installation & Database Setup

#### Step 1: Install PostgreSQL
- Download and install PostgreSQL from: https://www.postgresql.org/download/
- During installation, set a password for the `postgres` user (remember this password!)
- Make sure PostgreSQL is running on port 5432
- Add PostgreSQL to your system PATH (usually done automatically during installation)

#### Step 2: Create the CareLink Database
Open PostgreSQL command line (psql) or pgAdmin and run:

```sql
-- Connect as postgres user
-- psql -U postgres

-- Create the database
CREATE DATABASE "CareLink";

-- Connect to the database
\c CareLink
```

#### Step 3: Clone and Setup Project
```bash
# Clone the repository
git clone [repository-url]

# Navigate to the project directory
cd CareLink/carelink_app

# Install Flutter dependencies
flutter pub get
```

#### Step 4: Run Database Setup Script
Execute the setup.sql file in the database:

```bash
# Run the setup script (replace 'your_password' with your actual PostgreSQL password)
psql -U postgres -d CareLink -f database/setup.sql
```

**OR** copy and paste the contents of `database/setup.sql` into pgAdmin Query Tool and execute.

**Note**: The SQL script uses `PRINT` statements which may not work in all PostgreSQL versions. If you see errors about `PRINT`, you can ignore them as they're just informational messages.

#### Step 5: Update Database Configuration
Update the database credentials in `lib/config/database_config.dart`:

```dart
static const String password = 'your_actual_password'; // Replace with your PostgreSQL password
```

Make sure the database name exactly matches: `CareLink` (case-sensitive)

#### Step 6: Run the Application
```bash
flutter run -d chrome
```

Check the console for:
- ✅ Connected to PostgreSQL database: CareLink
- ✅ Database tables created/verified

### Quick Start (Without Database)

If you want to test the app quickly without setting up PostgreSQL:

```bash
# Navigate to project directory
cd CareLink/carelink_app

# Install dependencies
flutter pub get

# Run the app (will use in-memory storage)
flutter run -d chrome
```

The app will automatically fall back to local storage and still demonstrate all features.

### Alternative Setup Methods

#### Method 1: Using pgAdmin (GUI)
1. Open pgAdmin
2. Connect to your PostgreSQL server
3. Right-click "Databases" → Create → Database
4. Name: `CareLink`
5. Right-click `CareLink` → Query Tool
6. Copy and paste contents of `database/setup.sql`
7. Execute (F5)

#### Method 2: Command Line (Detailed)
```bash
# Step 1: Connect to PostgreSQL
psql -U postgres

# Step 2: Create database
postgres=# CREATE DATABASE "CareLink";

# Step 3: Connect to new database  
postgres=# \c CareLink

# Step 4: Run setup script
CareLink=# \i C:/Users/ragha/OneDrive/Desktop/CareLink/carelink_app/database/setup.sql

# Step 5: Verify tables created
CareLink=# \dt
```

### Database Schema Overview

#### Authentication Tables:
- **auth_users**: User credentials and login information
- **user_sessions**: Persistent login sessions (30-day expiry)
- **otp_verifications**: OTP codes for mobile verification

#### App Data Tables:
- **users**: User profile and preferences
- **mood_entries**: Daily mood tracking
- **habits**: Habit tracking and streaks
- **assessments**: Mental health assessments
- **screen_time_logs**: Device usage tracking
- **community_posts**: Community board posts

### Troubleshooting

#### If PostgreSQL connection fails:
- **Check PostgreSQL Service**: Ensure PostgreSQL service is running in Windows Services
- **Verify Database Name**: Database name must be exactly "CareLink" (case-sensitive)
- **Check Password**: Verify username/password in `database_config.dart` matches your PostgreSQL setup
- **Port Check**: Ensure PostgreSQL is running on port 5432 (default)
- **Firewall**: Check if Windows Firewall is blocking PostgreSQL
- **Path Issues**: Ensure PostgreSQL `bin` directory is in your system PATH

#### If setup.sql fails to run:
```bash
# Alternative method - run psql with password prompt
psql -U postgres -d CareLink

# Then paste the SQL commands manually
```

#### If Flutter dependencies fail:
```bash
# Clean and reinstall dependencies
flutter clean
flutter pub get
```

#### App will fall back to in-memory storage if PostgreSQL is unavailable
The app will still work with local storage if database connection fails.

#### To completely reset the database:
```sql
-- Connect to postgres default database first
psql -U postgres

-- Drop and recreate
DROP DATABASE "CareLink";
CREATE DATABASE "CareLink";

-- Then run setup.sql again
\c CareLink
\i database/setup.sql
```

#### Common Error Solutions:

**Error: "database CareLink does not exist"**
- Run: `CREATE DATABASE "CareLink";` in psql first

**Error: "password authentication failed"**
- Check password in `database_config.dart`
- Try resetting PostgreSQL password

**Error: "could not connect to server"**
- Restart PostgreSQL service
- Check if PostgreSQL is installed and running

**Error: "PRINT command not found"**
- Ignore this error - it's just informational messages
- The tables should still be created successfully

### Features Enabled After Setup:

✅ **Persistent User Registration**: Users register once and never need to register again
✅ **Persistent Login Sessions**: Users stay logged in across app restarts (30-day sessions)
✅ **Secure Password Storage**: Passwords are hashed using SHA-256
✅ **Session Management**: Automatic cleanup of expired sessions and OTPs
✅ **Fallback Support**: App works with in-memory storage if PostgreSQL is unavailable

### User Experience Flow:

1. **First Time**: User registers → completes onboarding → sees personalized home
2. **Subsequent Opens**: App automatically logs user in → goes directly to personalized home
3. **Manual Logout**: User can sign out manually if needed
4. **Session Expiry**: Sessions expire after 30 days for security

## 📊 Health Standards Integration

CareLink implements evidence-based health standards:
- **Sleep**: 7-9 hours for adults, 8-10 hours for teens
- **Physical Activity**: 150 minutes moderate exercise weekly
- **Screen Time**: <2 hours recreational screen time for teens
- **Stress Management**: Regular assessment and intervention
- **Social Connection**: Community engagement tracking

## 🎯 Target Audience

### Primary Users
- Young adults (18-35) in urban India
- College students and working professionals
- Individuals seeking accessible mental health support
- People navigating digital wellness challenges

### Use Cases
- Daily wellness tracking and habit formation
- Crisis support and emergency resource access
- Mental health self-assessment and monitoring
- Connection to professional Indian healthcare providers
- Digital detox and screen time management

## 🏆 Hackathon Highlights

### Innovation
- **Cultural Localization**: First comprehensive mental health app designed specifically for Indian users
- **Emergency Integration**: Seamless connection to Indian emergency services and crisis hotlines
- **Evidence-Based**: Clinical health standards integrated into user experience
- **Privacy-Focused**: User data protection with transparent permissions

### Technical Excellence
- **Cross-Platform**: Single codebase for iOS and Android
- **Scalable Architecture**: PostgreSQL backend ready for millions of users
- **Real-Time Features**: Live location-based resource discovery
- **Performance Optimized**: Efficient data handling and smooth user experience

### Social Impact
- **Accessibility**: Free mental health resources for underserved populations
- **Crisis Prevention**: Immediate access to suicide prevention and crisis support
- **Community Building**: Anonymous peer support platform
- **Health Promotion**: Evidence-based wellness education and tracking

## 📱 Demo Flow

1. **Onboarding**: Permissions setup and user profile creation
2. **Dashboard**: Personalized wellness overview with Indian context
3. **Assessment**: Mental health screening with clinical standards
4. **Resources**: Location-based Indian mental health services
5. **Crisis Support**: One-touch access to Indian emergency services
6. **Tracking**: Daily mood, habits, and wellness metrics
7. **Analytics**: Comprehensive wellness insights and trends

## 🔮 Future Roadmap

- **Phase 1**: Community board with anonymous peer support
- **Phase 2**: AI-powered wellness recommendations
- **Phase 3**: Integration with Indian health insurance systems
- **Phase 4**: Telemedicine partnerships with Indian hospitals
- **Phase 5**: Vernacular language expansion (Tamil, Telugu, Bengali, etc.)

## 🏥 Healthcare Partnerships (Planned)

- AIIMS (All India Institute of Medical Sciences)
- NIMHANS (National Institute of Mental Health and Neurosciences)
- Practo (Online healthcare platform)
- BetterLYF (Mental health platform)
- YourDOST (Emotional wellness platform)

## 📞 Support & Contact

For hackathon judges and technical questions:
- **Crisis Support**: In-app emergency button connects to 112
- **Mental Health**: In-app KIRAN helpline (1800-599-0019)
- **Technical Support**: Available during hackathon presentation

## 📄 License

This project is developed for hackathon purposes. Open source licensing under consideration for public release.

---

**Built with ❤️ for India's mental health and digital wellbeing**

*CareLink - Connecting you to wellness, one step at a time.*