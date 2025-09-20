import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as location_pkg;

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  static LocationService get instance => _instance;

  location_pkg.Location location = location_pkg.Location();
  Position? _lastKnownPosition;

  // Initialize location service
  Future<bool> initialize() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          return false;
        }
      }

      // Check permissions
      location_pkg.PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == location_pkg.PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != location_pkg.PermissionStatus.granted) {
          return false;
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error initializing location service: $e');
      return false;
    }
  }

  // Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      bool hasPermission = await Geolocator.checkPermission() != LocationPermission.denied;
      if (!hasPermission) {
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );

      _lastKnownPosition = position;
      return position;
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return _lastKnownPosition;
    }
  }

  // Get last known location
  Position? getLastKnownLocation() {
    return _lastKnownPosition;
  }

  // Calculate distance between two points
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  // Find nearby wellness facilities
  Future<List<Map<String, dynamic>>> findNearbyWellnessFacilities(Position position) async {
    try {
      // Mock data for demonstration - in a real app, you'd use a places API
      List<Map<String, dynamic>> facilities = [
        {
          'name': 'Central Park',
          'type': 'Park',
          'description': 'Large public park perfect for walking and outdoor exercise',
          'latitude': position.latitude + 0.01,
          'longitude': position.longitude + 0.01,
          'icon': Icons.park,
          'category': 'Exercise',
          'rating': 4.5,
          'distance': 0.8, // km
        },
        {
          'name': 'Wellness Center',
          'type': 'Health Center',
          'description': 'Comprehensive wellness and mental health services',
          'latitude': position.latitude + 0.005,
          'longitude': position.longitude - 0.01,
          'icon': Icons.local_hospital,
          'category': 'Mental Health',
          'rating': 4.8,
          'distance': 1.2, // km
        },
        {
          'name': 'Community Gym',
          'type': 'Fitness Center',
          'description': '24/7 fitness center with modern equipment',
          'latitude': position.latitude - 0.005,
          'longitude': position.longitude + 0.015,
          'icon': Icons.fitness_center,
          'category': 'Exercise',
          'rating': 4.3,
          'distance': 1.5, // km
        },
        {
          'name': 'Meditation Garden',
          'type': 'Peaceful Space',
          'description': 'Quiet garden area perfect for meditation and mindfulness',
          'latitude': position.latitude + 0.008,
          'longitude': position.longitude - 0.005,
          'icon': Icons.self_improvement,
          'category': 'Mindfulness',
          'rating': 4.6,
          'distance': 0.6, // km
        },
        {
          'name': 'Walking Trail',
          'type': 'Trail',
          'description': 'Scenic walking trail along the river',
          'latitude': position.latitude - 0.01,
          'longitude': position.longitude - 0.008,
          'icon': Icons.directions_walk,
          'category': 'Exercise',
          'rating': 4.4,
          'distance': 2.1, // km
        },
        {
          'name': 'Yoga Studio',
          'type': 'Studio',
          'description': 'Peaceful yoga studio offering various classes',
          'latitude': position.latitude + 0.003,
          'longitude': position.longitude + 0.008,
          'icon': Icons.spa,
          'category': 'Mindfulness',
          'rating': 4.7,
          'distance': 0.9, // km
        },
      ];

      // Calculate actual distances and sort by proximity
      for (var facility in facilities) {
        double distance = calculateDistance(
          position.latitude,
          position.longitude,
          facility['latitude'],
          facility['longitude'],
        ) / 1000; // Convert to kilometers
        facility['distance'] = double.parse(distance.toStringAsFixed(1));
      }

      // Sort by distance
      facilities.sort((a, b) => a['distance'].compareTo(b['distance']));

      return facilities;
    } catch (e) {
      debugPrint('Error finding nearby wellness facilities: $e');
      return [];
    }
  }

  // Get location-based recommendations
  Future<List<Map<String, dynamic>>> getLocationBasedRecommendations() async {
    try {
      Position? position = await getCurrentLocation();
      if (position == null) {
        return _getGenericRecommendations();
      }

      List<Map<String, dynamic>> recommendations = [];
      
      // Time-based recommendations
      int hour = DateTime.now().hour;
      
      if (hour >= 6 && hour < 10) {
        // Morning recommendations
        recommendations.addAll([
          {
            'title': 'Morning Walk',
            'description': 'Start your day with a refreshing walk in the nearby park',
            'type': 'exercise',
            'icon': Icons.directions_walk,
            'duration': '20-30 min',
            'priority': 'high',
          },
          {
            'title': 'Outdoor Meditation',
            'description': 'Find a quiet spot outdoors for morning meditation',
            'type': 'mindfulness',
            'icon': Icons.self_improvement,
            'duration': '10-15 min',
            'priority': 'medium',
          },
        ]);
      } else if (hour >= 12 && hour < 14) {
        // Lunch time recommendations
        recommendations.addAll([
          {
            'title': 'Lunch Break Walk',
            'description': 'Take a short walk to refresh your mind during lunch',
            'type': 'exercise',
            'icon': Icons.directions_walk,
            'duration': '15-20 min',
            'priority': 'medium',
          },
          {
            'title': 'Outdoor Eating',
            'description': 'Find a nearby park or outdoor space to enjoy your lunch',
            'type': 'social',
            'icon': Icons.park,
            'duration': '30 min',
            'priority': 'low',
          },
        ]);
      } else if (hour >= 17 && hour < 20) {
        // Evening recommendations
        recommendations.addAll([
          {
            'title': 'Evening Exercise',
            'description': 'Visit a nearby gym or go for an evening jog',
            'type': 'exercise',
            'icon': Icons.fitness_center,
            'duration': '30-45 min',
            'priority': 'high',
          },
          {
            'title': 'Social Activity',
            'description': 'Meet friends at a nearby café or community center',
            'type': 'social',
            'icon': Icons.people,
            'duration': '1-2 hours',
            'priority': 'medium',
          },
        ]);
      }

      // Weather-based recommendations (mock weather data)
      bool isGoodWeather = DateTime.now().day % 3 != 0; // Mock weather condition
      
      if (isGoodWeather) {
        recommendations.add({
          'title': 'Outdoor Activity',
          'description': 'Beautiful weather today! Perfect for outdoor activities',
          'type': 'exercise',
          'icon': Icons.wb_sunny,
          'duration': 'Variable',
          'priority': 'high',
        });
      } else {
        recommendations.add({
          'title': 'Indoor Wellness',
          'description': 'Try indoor yoga or visit a wellness center nearby',
          'type': 'mindfulness',
          'icon': Icons.home,
          'duration': '30-60 min',
          'priority': 'medium',
        });
      }

      return recommendations;
    } catch (e) {
      debugPrint('Error getting location-based recommendations: $e');
      return _getGenericRecommendations();
    }
  }

  // Generic recommendations when location is not available
  List<Map<String, dynamic>> _getGenericRecommendations() {
    return [
      {
        'title': 'Indoor Exercise',
        'description': 'Try home workouts or stretching exercises',
        'type': 'exercise',
        'icon': Icons.fitness_center,
        'duration': '20-30 min',
        'priority': 'medium',
      },
      {
        'title': 'Meditation',
        'description': 'Practice mindfulness meditation at home',
        'type': 'mindfulness',
        'icon': Icons.self_improvement,
        'duration': '10-15 min',
        'priority': 'high',
      },
      {
        'title': 'Social Connection',
        'description': 'Call a friend or family member',
        'type': 'social',
        'icon': Icons.phone,
        'duration': '15-30 min',
        'priority': 'medium',
      },
    ];
  }

  // Check if user is at home/work based on location patterns
  Future<String> getLocationContext() async {
    try {
      Position? position = await getCurrentLocation();
      if (position == null) {
        return 'unknown';
      }

      // In a real app, you would store user's home/work locations
      // and compare current location with them
      // For now, we'll use time-based heuristics
      
      int hour = DateTime.now().hour;
      
      if ((hour >= 18 && hour <= 23) || (hour >= 0 && hour <= 8)) {
        return 'home';
      } else if (hour >= 9 && hour <= 17) {
        return 'work';
      } else {
        return 'other';
      }
    } catch (e) {
      debugPrint('Error getting location context: $e');
      return 'unknown';
    }
  }

  // Get commute suggestions
  Future<List<Map<String, dynamic>>> getCommuteSuggestions() async {
    try {
      String context = await getLocationContext();
      
      List<Map<String, dynamic>> suggestions = [];
      
      if (context == 'work') {
        suggestions.addAll([
          {
            'title': 'Walk to Work',
            'description': 'If possible, walk part or all of the way to work',
            'type': 'exercise',
            'icon': Icons.directions_walk,
            'benefit': 'Burns calories and reduces stress',
          },
          {
            'title': 'Public Transport + Walk',
            'description': 'Get off one stop early and walk the rest',
            'type': 'exercise',
            'icon': Icons.directions_transit,
            'benefit': 'Combines convenience with exercise',
          },
          {
            'title': 'Bike to Work',
            'description': 'Cycle to work for great cardio exercise',
            'type': 'exercise',
            'icon': Icons.directions_bike,
            'benefit': 'Excellent cardiovascular workout',
          },
        ]);
      } else if (context == 'home') {
        suggestions.addAll([
          {
            'title': 'Evening Walk',
            'description': 'Take a relaxing walk around your neighborhood',
            'type': 'exercise',
            'icon': Icons.directions_walk,
            'benefit': 'Helps decompress after work',
          },
          {
            'title': 'Local Errands',
            'description': 'Walk or bike to nearby shops instead of driving',
            'type': 'exercise',
            'icon': Icons.local_grocery_store,
            'benefit': 'Incorporates movement into daily tasks',
          },
        ]);
      }
      
      return suggestions;
    } catch (e) {
      debugPrint('Error getting commute suggestions: $e');
      return [];
    }
  }

  // Track location-based activity
  Future<void> trackLocationActivity(String activityType, Position position) async {
    try {
      // In a real app, you would save this to the database
      debugPrint('Tracked activity: $activityType at ${position.latitude}, ${position.longitude}');
      
      // You could save to local storage or send to backend
      // await DatabaseService.instance.saveLocationActivity({
      //   'type': activityType,
      //   'latitude': position.latitude,
      //   'longitude': position.longitude,
      //   'timestamp': DateTime.now().toIso8601String(),
      // });
    } catch (e) {
      debugPrint('Error tracking location activity: $e');
    }
  }

  // Check if location services are available
  Future<bool> isLocationServiceAvailable() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      
      return serviceEnabled && 
             (permission == LocationPermission.whileInUse || 
              permission == LocationPermission.always);
    } catch (e) {
      debugPrint('Error checking location service availability: $e');
      return false;
    }
  }

  // Format distance
  String formatDistance(double distanceInKm) {
    if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).round()}m';
    } else {
      return '${distanceInKm.toStringAsFixed(1)}km';
    }
  }

  // Get area type based on location (mock implementation)
  String getAreaType(Position position) {
    // In a real app, you would use reverse geocoding
    // For now, return mock data based on coordinates
    double lat = position.latitude;
    double lon = position.longitude;
    
    // Mock logic based on coordinate patterns
    if ((lat + lon) % 0.1 < 0.03) {
      return 'urban';
    } else if ((lat + lon) % 0.1 < 0.07) {
      return 'suburban';
    } else {
      return 'rural';
    }
  }
}