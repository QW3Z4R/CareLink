// Health Standards and Baseline Values for CareLink App
// Based on clinical guidelines and digital wellbeing research

import 'package:flutter/material.dart';

class HealthStandards {
  // Sleep Standards (hours per night)
  static const Map<String, double> sleep = {
    'adults_min': 7.0,        // Adults (18-64 years)
    'adults_max': 9.0,
    'teens_min': 8.0,         // Teens (14-17 years)
    'teens_max': 10.0,
    'warning_min': 6.0,       // Warning zone boundaries
    'warning_max': 10.0,
    'problematic_min': 5.0,   // Problematic range
    'problematic_max': 10.0,
  };

  // Screen Time Standards (hours per day)
  static const Map<String, double> screenTime = {
    'healthy_max': 3.0,       // ≤ 2-3 hours/day for non-work use
    'risk_threshold': 5.0,    // > 5-6 hours/day (risk zone)
    'problematic_threshold': 6.0, // > 6 hours (problematic)
  };

  // Hydration Standards (liters per day)
  static const Map<String, double> hydration = {
    'min_recommended': 2.0,   // 2-3 liters/day
    'max_recommended': 3.0,
    'habit_tracker_min': 1.5, // 6-8 glasses/day (1.5-2L)
    'habit_tracker_max': 2.0,
    'problematic_threshold': 1.0, // < 1 liter/day
  };

  // Physical Activity Standards (minutes per day)
  static const Map<String, int> exercise = {
    'daily_recommended': 30,   // 30 mins/day moderate activity
    'weekly_recommended': 150, // 150 mins/week total
    'minimum_frequency': 5,    // 5 days per week
    'problematic_frequency': 1, // < once per week
  };

  // Mindfulness/Meditation Standards (minutes per day)
  static const Map<String, int> mindfulness = {
    'minimum_beneficial': 5,   // Even 5 mins/day gives benefit
    'good_practice_min': 10,   // 10-20 mins/day
    'good_practice_max': 20,
  };

  // Mood Scale Standards (1-5 scale)
  static const Map<String, int> mood = {
    'very_positive': 5,        // Very Positive (happy, energetic)
    'positive': 4,             // Positive (calm, content)
    'neutral': 3,              // Neutral (okay, average day)
    'negative': 2,             // Negative (stressed, anxious)
    'very_negative': 1,        // Very Negative (sad, overwhelmed)
    'healthy_min': 3,          // Healthy trend: majority 3-5
    'healthy_max': 5,
    'problematic_max': 4,      // 0-4 = low mood (when converted to 0-10 scale)
  };

  // Mood Scale Standards (0-10 alternative scale)
  static const Map<String, int> moodExtended = {
    'stable_positive_min': 6,  // 6-10 = stable/positive
    'stable_positive_max': 10,
    'low_mood_max': 4,         // 0-4 = low mood
  };

  // Stress Standards (PSS score, 0-40 scale)
  static const Map<String, int> stress = {
    'low_stress_max': 13,      // 0-13 = low stress
    'mild_stress_min': 14,     // 14-26 = moderate stress
    'mild_stress_max': 26,
    'high_stress_min': 27,     // 27-40 = high stress
    'high_stress_max': 40,
  };

  // Anxiety Standards (GAD-7 score, 0-21 scale)
  static const Map<String, int> anxiety = {
    'minimal_max': 4,          // 0-4 = minimal anxiety
    'mild_min': 5,             // 5-9 = mild anxiety
    'mild_max': 9,
    'moderate_severe_min': 10, // 10+ = moderate/severe anxiety
    'severe_min': 15,          // 15+ = severe anxiety
  };

  // DASS-21 Stress Subscale (0-21 scale)
  static const Map<String, int> stressDASS21 = {
    'normal_max': 7,           // 0-7 = Normal
    'mild_min': 8,             // 8-13 = Mild
    'mild_max': 13,
    'moderate_min': 14,        // 14-20 = Moderate
    'moderate_max': 20,
    'severe_min': 21,          // 21+ = Severe
  };

  // Helper Methods for Assessment
  static String getSleepAssessment(double hours) {
    if (hours >= sleep['adults_min']! && hours <= sleep['adults_max']!) {
      return 'Optimal';
    } else if (hours >= sleep['warning_min']! && hours <= sleep['warning_max']!) {
      return 'Acceptable';
    } else if (hours < sleep['problematic_min']! || hours > sleep['problematic_max']!) {
      return 'Problematic';
    } else {
      return 'Needs Improvement';
    }
  }

  static String getScreenTimeAssessment(double hours) {
    if (hours <= screenTime['healthy_max']!) {
      return 'Healthy';
    } else if (hours <= screenTime['risk_threshold']!) {
      return 'Moderate';
    } else if (hours >= screenTime['problematic_threshold']!) {
      return 'Problematic';
    } else {
      return 'At Risk';
    }
  }

  static String getMoodAssessment(int rating, {bool extendedScale = false}) {
    if (extendedScale) {
      // 0-10 scale
      if (rating >= moodExtended['stable_positive_min']!) {
        return 'Stable/Positive';
      } else if (rating <= moodExtended['low_mood_max']!) {
        return 'Low Mood';
      } else {
        return 'Neutral';
      }
    } else {
      // 1-5 scale
      if (rating >= mood['healthy_min']!) {
        return 'Healthy Range';
      } else if (rating == mood['negative']!) {
        return 'Needs Attention';
      } else {
        return 'Concerning';
      }
    }
  }

  static String getStressAssessment(int score) {
    if (score <= stress['low_stress_max']!) {
      return 'Low Stress';
    } else if (score <= stress['mild_stress_max']!) {
      return 'Moderate Stress';
    } else {
      return 'High Stress';
    }
  }

  static String getAnxietyAssessment(int score) {
    if (score <= anxiety['minimal_max']!) {
      return 'Minimal Anxiety';
    } else if (score <= anxiety['mild_max']!) {
      return 'Mild Anxiety';
    } else if (score >= anxiety['moderate_severe_min']!) {
      return 'Moderate/Severe Anxiety';
    } else {
      return 'Elevated Anxiety';
    }
  }

  static String getExerciseAssessment(int minutesPerWeek) {
    if (minutesPerWeek >= exercise['weekly_recommended']!) {
      return 'Excellent';
    } else if (minutesPerWeek >= exercise['weekly_recommended']! * 0.7) {
      return 'Good';
    } else if (minutesPerWeek >= exercise['daily_recommended']!) {
      return 'Needs Improvement';
    } else {
      return 'Insufficient';
    }
  }

  static String getHydrationAssessment(double liters) {
    if (liters >= hydration['min_recommended']! && liters <= hydration['max_recommended']!) {
      return 'Optimal';
    } else if (liters >= hydration['habit_tracker_min']!) {
      return 'Good';
    } else if (liters < hydration['problematic_threshold']!) {
      return 'Insufficient';
    } else {
      return 'Needs Improvement';
    }
  }

  // Get color coding for assessments
  static Color getAssessmentColor(String assessment) {
    switch (assessment.toLowerCase()) {
      case 'optimal':
      case 'excellent':
      case 'healthy':
      case 'low stress':
      case 'minimal anxiety':
      case 'stable/positive':
        return Colors.green;
      case 'good':
      case 'acceptable':
      case 'healthy range':
        return Colors.lightGreen;
      case 'moderate':
      case 'neutral':
      case 'needs improvement':
      case 'moderate stress':
      case 'mild anxiety':
        return Colors.orange;
      case 'at risk':
      case 'needs attention':
      case 'elevated anxiety':
        return Colors.deepOrange;
      case 'problematic':
      case 'concerning':
      case 'high stress':
      case 'moderate/severe anxiety':
      case 'insufficient':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get recommendations based on assessment
  static List<String> getRecommendations(String category, String assessment) {
    final Map<String, Map<String, List<String>>> recommendations = {
      'sleep': {
        'problematic': [
          'Establish a consistent sleep schedule',
          'Limit screen time 1-2 hours before bed',
          'Create a relaxing bedtime routine',
          'Consider consulting a healthcare provider'
        ],
        'needs improvement': [
          'Try to maintain 7-9 hours of sleep nightly',
          'Use guided sleep meditations',
          'Reduce caffeine intake after 2 PM'
        ],
      },
      'screen_time': {
        'problematic': [
          'Set strict app time limits',
          'Use digital detox features',
          'Schedule regular screen-free breaks',
          'Replace screen time with physical activities'
        ],
        'at risk': [
          'Monitor your daily usage',
          'Set hourly break reminders',
          'Try the 20-20-20 rule for eye health'
        ],
      },
      'mood': {
        'concerning': [
          'Practice daily mindfulness exercises',
          'Engage in regular physical activity',
          'Connect with friends and family',
          'Consider professional support if persistent'
        ],
        'needs attention': [
          'Use mood tracking to identify patterns',
          'Try stress-reduction techniques',
          'Maintain a gratitude journal'
        ],
      },
      'stress': {
        'high stress': [
          'Practice daily stress-reduction exercises',
          'Try progressive muscle relaxation',
          'Consider time management techniques',
          'Seek professional help if overwhelming'
        ],
        'moderate stress': [
          'Use breathing exercises during stressful moments',
          'Regular physical exercise can help',
          'Ensure adequate sleep and nutrition'
        ],
      },
    };

    return recommendations[category]?[assessment.toLowerCase()] ?? [
      'Continue monitoring your progress',
      'Maintain healthy habits',
      'Celebrate your achievements'
    ];
  }
}