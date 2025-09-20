import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';

class MentalHealthResourcesService {
  static final MentalHealthResourcesService _instance = MentalHealthResourcesService._internal();
  factory MentalHealthResourcesService() => _instance;
  MentalHealthResourcesService._internal();

  static MentalHealthResourcesService get instance => _instance;

  // Emergency and crisis hotlines (available everywhere in India)
  final List<Map<String, dynamic>> _globalResources = [
    {
      'name': 'KIRAN Mental Health Helpline',
      'type': 'Crisis Hotline',
      'phone': '1800-599-0019',
      'website': 'https://mohfw.gov.in',
      'description': '24/7 free mental health support by Ministry of Health',
      'availability': '24/7',
      'icon': Icons.emergency,
      'priority': 'high',
      'languages': ['Hindi', 'English', 'Regional Languages'],
      'category': 'Crisis Support',
    },
    {
      'name': 'Vandrevala Foundation Helpline',
      'type': 'Crisis Support',
      'phone': '9999 666 555',
      'website': 'https://vandrevalafoundation.com',
      'description': 'Free 24/7 crisis support and counseling',
      'availability': '24/7',
      'icon': Icons.support_agent,
      'priority': 'high',
      'languages': ['Hindi', 'English'],
      'category': 'Crisis Support',
    },
    {
      'name': 'Sneha Suicide Prevention',
      'type': 'Suicide Prevention',
      'phone': '044-24640050',
      'website': 'https://snehaindia.org',
      'description': '24/7 suicide prevention helpline',
      'availability': '24/7',
      'icon': Icons.emergency,
      'priority': 'high',
      'languages': ['Tamil', 'English', 'Hindi'],
      'category': 'Crisis Support',
    },
    {
      'name': 'Sumaitri Delhi',
      'type': 'Crisis Support',
      'phone': '011-23389090',
      'website': 'https://sumaitri.net',
      'description': 'Emotional support and crisis intervention',
      'availability': '24/7',
      'icon': Icons.favorite,
      'priority': 'high',
      'languages': ['Hindi', 'English'],
      'category': 'Crisis Support',
    },
    {
      'name': 'Aasra Mumbai',
      'type': 'Crisis Support',
      'phone': '91-9820466726',
      'website': 'https://aasra.info',
      'description': '24/7 crisis helpline and counseling',
      'availability': '24/7',
      'icon': Icons.phone,
      'priority': 'high',
      'languages': ['Hindi', 'English', 'Marathi'],
      'category': 'Crisis Support',
    },
    {
      'name': 'iCall Psychosocial Helpline',
      'type': 'Mental Health Support',
      'phone': '9152987821',
      'website': 'https://icallhelpline.org',
      'description': 'Professional psychosocial support',
      'availability': 'Mon-Sat 8AM-10PM',
      'icon': Icons.psychology,
      'priority': 'medium',
      'languages': ['Hindi', 'English', 'Marathi'],
      'category': 'Mental Health',
    },
    {
      'name': 'Manastha Helpline',
      'type': 'Mental Health Support',
      'phone': '080-25497777',
      'website': 'https://manastha.com',
      'description': 'Mental health awareness and support',
      'availability': '24/7',
      'icon': Icons.healing,
      'priority': 'medium',
      'languages': ['Kannada', 'English', 'Hindi'],
      'category': 'Mental Health',
    },
    {
      'name': 'Roshni Hyderabad',
      'type': 'Crisis Support',
      'phone': '040-66202000',
      'website': 'https://roshni.ngo',
      'description': 'Crisis intervention and emotional support',
      'availability': '24/7',
      'icon': Icons.lightbulb,
      'priority': 'high',
      'languages': ['Telugu', 'Hindi', 'English'],
      'category': 'Crisis Support',
    },
  ];

  // Get location-based mental health resources
  Future<Map<String, dynamic>> getLocationBasedResources() async {
    try {
      Position? position = await LocationService.instance.getCurrentLocation();
      
      if (position != null) {
        String location = await _determineLocation(position);
        return {
          'location': location,
          'localResources': _getLocalResources(location),
          'globalResources': _globalResources,
          'emergencyContacts': _getEmergencyContacts(location),
          'therapists': _getLocalTherapists(location),
          'supportGroups': _getLocalSupportGroups(location),
        };
      } else {
        return {
          'location': 'Unknown',
          'localResources': [],
          'globalResources': _globalResources,
          'emergencyContacts': _getEmergencyContacts('US'),
          'therapists': _getGenericTherapistInfo(),
          'supportGroups': _getGenericSupportGroups(),
        };
      }
    } catch (e) {
      debugPrint('Error getting mental health resources: $e');
      return {
        'location': 'Unknown',
        'localResources': [],
        'globalResources': _globalResources,
        'emergencyContacts': _getEmergencyContacts('US'),
        'therapists': _getGenericTherapistInfo(),
        'supportGroups': _getGenericSupportGroups(),
      };
    }
  }

  // Determine user's location (mock implementation for Indian cities)
  Future<String> _determineLocation(Position position) async {
    // In a real app, you would use reverse geocoding
    // For demo purposes, we'll return different Indian cities based on coordinates
    double lat = position.latitude;
    double lon = position.longitude;
    
    // Mock location determination based on coordinate ranges for major Indian cities
    if (lat >= 28.4 && lat <= 28.9 && lon >= 76.8 && lon <= 77.5) {
      return 'Delhi, India';
    } else if (lat >= 19.0 && lat <= 19.3 && lon >= 72.7 && lon <= 73.1) {
      return 'Mumbai, India';
    } else if (lat >= 12.8 && lat <= 13.2 && lon >= 77.4 && lon <= 77.8) {
      return 'Bangalore, India';
    } else if (lat >= 17.2 && lat <= 17.6 && lon >= 78.2 && lon <= 78.7) {
      return 'Hyderabad, India';
    } else if (lat >= 13.0 && lat <= 13.2 && lon >= 80.1 && lon <= 80.4) {
      return 'Chennai, India';
    } else if (lat >= 22.4 && lat <= 22.8 && lon >= 88.2 && lon <= 88.5) {
      return 'Kolkata, India';
    } else if (lat >= 18.4 && lat <= 18.7 && lon >= 73.7 && lon <= 74.0) {
      return 'Pune, India';
    } else if (lat >= 23.0 && lat <= 23.3 && lon >= 72.4 && lon <= 72.8) {
      return 'Ahmedabad, India';
    } else {
      return 'India';
    }
  }

  // Get local resources based on location
  List<Map<String, dynamic>> _getLocalResources(String location) {
    Map<String, List<Map<String, dynamic>>> locationResources = {
      'Delhi, India': [
        {
          'name': 'AIIMS Psychiatry Emergency',
          'type': 'Emergency Mental Health',
          'phone': '011-26594405',
          'address': 'AIIMS, Ansari Nagar, New Delhi 110029',
          'description': '24/7 psychiatric emergency services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Delhi Psychiatry Centre',
          'type': 'Mental Health Center',
          'phone': '011-26857705',
          'address': 'Paschim Vihar, New Delhi',
          'description': 'Comprehensive mental health services',
          'availability': 'Mon-Sat 9AM-6PM',
          'icon': Icons.local_hospital,
          'priority': 'medium',
          'category': 'Mental Health',
        },
        {
          'name': 'Minds Foundation',
          'type': 'NGO Support',
          'phone': '011-22334455',
          'website': 'https://mindsfoundation.org',
          'description': 'Mental health awareness and support',
          'availability': 'Business Hours',
          'icon': Icons.support,
          'priority': 'medium',
          'category': 'Support Services',
        },
      ],
      'Mumbai, India': [
        {
          'name': 'KEM Hospital Psychiatry',
          'type': 'Emergency Mental Health',
          'phone': '022-24107000',
          'address': 'Parel, Mumbai 400012',
          'description': '24/7 psychiatric emergency services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Masina Hospital Mental Health',
          'type': 'Mental Health Center',
          'phone': '022-24976688',
          'address': 'Byculla, Mumbai',
          'description': 'Specialized mental health treatment',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Mumbai Psychiatric Society',
          'type': 'Professional Network',
          'phone': '022-24356789',
          'website': 'https://mumbaipsychiatric.org',
          'description': 'Psychiatric consultation and referrals',
          'availability': 'Business Hours',
          'icon': Icons.psychology,
          'priority': 'medium',
          'category': 'Mental Health',
        },
      ],
      'Bangalore, India': [
        {
          'name': 'NIMHANS Emergency',
          'type': 'Emergency Mental Health',
          'phone': '080-26995000',
          'address': 'Hosur Road, Bangalore 560029',
          'description': 'Premier mental health institute with 24/7 emergency',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Asha Hospital Psychiatry',
          'type': 'Mental Health Center',
          'phone': '080-28612000',
          'address': 'Banaswadi, Bangalore',
          'description': 'Comprehensive psychiatric services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Parivarthan Counselling',
          'type': 'Counselling Center',
          'phone': '080-25587890',
          'description': 'Individual and family counselling',
          'availability': 'Mon-Sat 9AM-7PM',
          'icon': Icons.psychology,
          'priority': 'medium',
          'category': 'Mental Health',
        },
      ],
      'Hyderabad, India': [
        {
          'name': 'NIMHH Emergency',
          'type': 'Emergency Mental Health',
          'phone': '040-27789000',
          'address': 'Tarnaka, Hyderabad 500017',
          'description': 'National Institute of Mental Health emergency services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Apollo Hospitals Psychiatry',
          'type': 'Mental Health Center',
          'phone': '040-23607777',
          'address': 'Jubilee Hills, Hyderabad',
          'description': 'Advanced psychiatric treatment',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
      ],
      'Chennai, India': [
        {
          'name': 'Institute of Mental Health',
          'type': 'Government Mental Health',
          'phone': '044-25440500',
          'address': 'Kilpauk, Chennai 600010',
          'description': 'Government mental health services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Apollo Hospitals Psychiatry',
          'type': 'Mental Health Center',
          'phone': '044-28290200',
          'address': 'Greams Road, Chennai',
          'description': 'Private psychiatric services',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
      ],
      'Kolkata, India': [
        {
          'name': 'Pavlov Hospital',
          'type': 'Mental Health Hospital',
          'phone': '033-24756789',
          'address': 'Kolkata, West Bengal',
          'description': 'Specialized mental health hospital',
          'availability': '24/7',
          'icon': Icons.local_hospital,
          'priority': 'high',
          'category': 'Emergency Care',
        },
        {
          'name': 'Mental Health Foundation',
          'type': 'Support Organization',
          'phone': '033-22334455',
          'description': 'Mental health advocacy and support',
          'availability': 'Business Hours',
          'icon': Icons.support,
          'priority': 'medium',
          'category': 'Support Services',
        },
      ],
    };

    return locationResources[location] ?? [];
  }

  // Get emergency contacts based on location
  List<Map<String, dynamic>> _getEmergencyContacts(String location) {
    return [
      {
        'name': 'Emergency Services',
        'phone': '112',
        'description': 'Police, Fire, Medical Emergency (India)',
        'type': 'Emergency',
        'icon': Icons.emergency,
        'priority': 'critical',
      },
      {
        'name': 'Police',
        'phone': '100',
        'description': 'Police emergency services',
        'type': 'Police Emergency',
        'icon': Icons.local_police,
        'priority': 'high',
      },
      {
        'name': 'Ambulance',
        'phone': '108',
        'description': 'Medical emergency and ambulance',
        'type': 'Medical Emergency',
        'icon': Icons.medical_services,
        'priority': 'high',
      },
      {
        'name': 'Fire Service',
        'phone': '101',
        'description': 'Fire emergency services',
        'type': 'Fire Emergency',
        'icon': Icons.fire_truck,
        'priority': 'high',
      },
    ];
  }

  // Get local therapists (mock data for India)
  List<Map<String, dynamic>> _getLocalTherapists(String location) {
    // In a real app, this would integrate with Indian therapist directories or APIs
    return [
      {
        'name': 'Dr. Priya Sharma, MD Psychiatry',
        'specialty': 'Depression & Anxiety Disorders',
        'phone': '+91-98765-43210',
        'address': 'Near ${location.split(',')[0]}',
        'rating': 4.8,
        'acceptsInsurance': true,
        'languages': ['Hindi', 'English'],
        'sessionType': ['In-Person', 'Online'],
        'icon': Icons.psychology,
        'category': 'Psychiatrist',
        'fees': '₹1500-2500 per session',
      },
      {
        'name': 'Dr. Rajesh Kumar, Clinical Psychologist',
        'specialty': 'Cognitive Behavioral Therapy',
        'phone': '+91-98765-43211',
        'address': 'Near ${location.split(',')[0]}',
        'rating': 4.9,
        'acceptsInsurance': true,
        'languages': ['Hindi', 'English', 'Punjabi'],
        'sessionType': ['In-Person', 'Online'],
        'icon': Icons.psychology,
        'category': 'Clinical Psychologist',
        'fees': '₹1200-2000 per session',
      },
      {
        'name': 'Ms. Sunita Patel, Counselling Psychologist',
        'specialty': 'Family & Relationship Counseling',
        'phone': '+91-98765-43212',
        'address': 'Near ${location.split(',')[0]}',
        'rating': 4.7,
        'acceptsInsurance': false,
        'languages': ['Hindi', 'English', 'Gujarati'],
        'sessionType': ['In-Person', 'Online'],
        'icon': Icons.psychology,
        'category': 'Counselling Psychologist',
        'fees': '₹800-1500 per session',
      },
      {
        'name': 'Dr. Anjali Mehta, Psychiatrist',
        'specialty': 'Child & Adolescent Mental Health',
        'phone': '+91-98765-43213',
        'address': 'Near ${location.split(',')[0]}',
        'rating': 4.6,
        'acceptsInsurance': true,
        'languages': ['Hindi', 'English', 'Marathi'],
        'sessionType': ['In-Person'],
        'icon': Icons.psychology,
        'category': 'Child Psychiatrist',
        'fees': '₹1800-3000 per session',
      },
    ];
  }

  // Get local support groups
  List<Map<String, dynamic>> _getLocalSupportGroups(String location) {
    return [
      {
        'name': 'Depression Support Group India',
        'type': 'Support Group',
        'location': 'Community Center - ${location.split(',')[0]}',
        'schedule': 'Saturdays 4:00 PM',
        'contact': '+91-98765-00200',
        'description': 'Peer support for depression and mood disorders',
        'cost': 'Free',
        'icon': Icons.group,
        'category': 'Mood Disorders',
        'languages': ['Hindi', 'English'],
      },
      {
        'name': 'Anxiety Support Circle',
        'type': 'Support Group',
        'location': 'Health Center - ${location.split(',')[0]}',
        'schedule': 'Thursdays 6:30 PM',
        'contact': '+91-98765-00201',
        'description': 'Support group for anxiety disorders',
        'cost': 'Free',
        'icon': Icons.group,
        'category': 'Anxiety',
        'languages': ['Hindi', 'English'],
      },
      {
        'name': 'Mental Health Awareness Group',
        'type': 'Support Group',
        'location': 'NGO Center - ${location.split(',')[0]}',
        'schedule': 'Sundays 3:00 PM',
        'contact': '+91-98765-00202',
        'description': 'General mental health support and awareness',
        'cost': 'Free',
        'icon': Icons.group,
        'category': 'General Support',
        'languages': ['Hindi', 'English', 'Regional'],
      },
      {
        'name': 'Family Support Network',
        'type': 'Support Group',
        'location': 'Community Hall - ${location.split(',')[0]}',
        'schedule': 'First Saturday of Month 5:00 PM',
        'contact': '+91-98765-00203',
        'description': 'Support for families affected by mental health issues',
        'cost': 'Free',
        'icon': Icons.group,
        'category': 'Family Support',
        'languages': ['Hindi', 'English'],
      },
    ];
  }

  // Generic therapist info when location is unknown
  List<Map<String, dynamic>> _getGenericTherapistInfo() {
    return [
      {
        'name': 'Find Indian Mental Health Professionals',
        'description': 'Use these platforms to find local therapists in India',
        'resources': [
          {
            'name': 'Practo',
            'website': 'https://practo.com',
            'description': 'Find psychiatrists and psychologists online',
          },
          {
            'name': 'BetterLYF',
            'website': 'https://betterlyf.com',
            'description': 'Online counseling and therapy platform',
          },
          {
            'name': 'Talkspace India',
            'website': 'https://talkspace.com',
            'description': 'Online therapy and counseling',
          },
          {
            'name': 'Indian Psychiatric Society',
            'website': 'https://indianpsychiatricsociety.org',
            'description': 'Directory of certified psychiatrists',
          },
          {
            'name': 'YourDOST',
            'website': 'https://yourdost.com',
            'description': 'Emotional wellness coaching',
          },
        ],
        'icon': Icons.search,
        'category': 'Online Resources',
      },
    ];
  }

  // Generic support groups when location is unknown
  List<Map<String, dynamic>> _getGenericSupportGroups() {
    return [
      {
        'name': 'Online Mental Health Support',
        'description': 'Virtual support groups and Indian mental health forums',
        'resources': [
          {
            'name': 'Mental Health India',
            'website': 'https://mentalhealthindia.net',
            'description': 'Online community and support forums',
          },
          {
            'name': 'iCall Support',
            'website': 'https://icallhelpline.org',
            'description': 'Psychosocial support and online groups',
          },
          {
            'name': 'Manas Foundation',
            'website': 'https://manasfoundation.in',
            'description': 'Mental health resources and support',
          },
          {
            'name': 'White Swan Foundation',
            'website': 'https://whiteswanfoundation.org',
            'description': 'Mental health awareness and community',
          },
        ],
        'icon': Icons.forum,
        'category': 'Online Support',
      },
    ];
  }

  // Get crisis resources for immediate help
  List<Map<String, dynamic>> getCrisisResources() {
    return _globalResources
        .where((resource) => resource['priority'] == 'high')
        .toList();
  }

  // Get all resources by category
  Future<Map<String, List<Map<String, dynamic>>>> getResourcesByCategory() async {
    final allResources = await getLocationBasedResources();
    
    Map<String, List<Map<String, dynamic>>> categorized = {
      'Crisis Support': [],
      'Emergency Care': [],
      'Mental Health': [],
      'Support Services': [],
      'Therapists': [],
      'Support Groups': [],
    };

    // Categorize global resources
    for (var resource in allResources['globalResources'] ?? []) {
      String category = resource['category'] ?? 'Other';
      categorized[category] = categorized[category] ?? [];
      categorized[category]!.add(resource);
    }

    // Categorize local resources
    for (var resource in allResources['localResources'] ?? []) {
      String category = resource['category'] ?? 'Other';
      categorized[category] = categorized[category] ?? [];
      categorized[category]!.add(resource);
    }

    // Add therapists and support groups
    categorized['Therapists'] = allResources['therapists'] ?? [];
    categorized['Support Groups'] = allResources['supportGroups'] ?? [];

    return categorized;
  }

  // Format phone number for calling
  String formatPhoneNumber(String phone) {
    // Remove any non-numeric characters except for specific text instructions
    if (phone.toLowerCase().contains('text')) {
      return phone;
    }
    
    // Basic phone number formatting
    String cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    } else if (cleaned.length == 11 && cleaned.startsWith('1')) {
      return '1-${cleaned.substring(1, 4)}-${cleaned.substring(4, 7)}-${cleaned.substring(7)}';
    }
    
    return phone; // Return original if formatting fails
  }

  // Check if it's an emergency situation based on keywords
  bool isEmergencyKeyword(String text) {
    final emergencyKeywords = [
      'suicide', 'kill myself', 'end my life', 'hurt myself',
      'emergency', 'crisis', 'help me', 'desperate',
      'can\'t go on', 'want to die', 'self harm'
    ];
    
    String lowerText = text.toLowerCase();
    return emergencyKeywords.any((keyword) => lowerText.contains(keyword));
  }

  // Get immediate crisis intervention
  Map<String, dynamic> getCrisisIntervention() {
    return {
      'immediate': {
        'title': 'If you\'re in immediate danger',
        'actions': [
          'Call 911 (Emergency Services)',
          'Go to your nearest emergency room',
          'Call 988 (Suicide Prevention Lifeline)',
        ],
        'color': Colors.red,
      },
      'urgent': {
        'title': 'If you need someone to talk to right now',
        'actions': [
          'Call 988 (Suicide Prevention Lifeline)',
          'Text HOME to 741741 (Crisis Text Line)',
          'Call 1-800-662-4357 (SAMHSA Helpline)',
        ],
        'color': Colors.orange,
      },
      'support': {
        'title': 'For ongoing support',
        'actions': [
          'Contact a local therapist',
          'Join a support group',
          'Reach out to friends or family',
        ],
        'color': Colors.blue,
      },
    };
  }
}