import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:flutter/foundation.dart';

/// Unified analytics service that tracks events to both Firebase Analytics and Mixpanel.
/// 
/// Usage:
/// ```dart
/// await AnalyticsService.instance.initialize();
/// AnalyticsService.instance.logScreenView('HomeScreen');
/// AnalyticsService.instance.logEvent('button_clicked', parameters: {'button_name': 'submit'});
/// ```
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  static AnalyticsService get instance => _instance;

  FirebaseAnalytics? _firebaseAnalytics;
  Mixpanel? _mixpanel;
  bool _initialized = false;

  AnalyticsService._internal();

  /// Initialize both Firebase Analytics and Mixpanel.
  /// Call this once during app startup, after Firebase.initializeApp().
  Future<void> initialize({String? mixpanelToken}) async {
    if (_initialized) return;

    try {
      // Initialize Firebase Analytics
      _firebaseAnalytics = FirebaseAnalytics.instance;
      await _firebaseAnalytics!.setAnalyticsCollectionEnabled(true);
      
      // Initialize Mixpanel
      // Replace with your actual Mixpanel token
      final token = mixpanelToken ?? 'YOUR_MIXPANEL_TOKEN_HERE';
      _mixpanel = await Mixpanel.init(
        token,
        trackAutomaticEvents: true,
      );

      _initialized = true;
      debugPrint('✅ Analytics initialized successfully');
    } catch (e) {
      debugPrint('❌ Analytics initialization failed: $e');
    }
  }

  /// Get Firebase Analytics observer for navigation tracking
  FirebaseAnalyticsObserver getAnalyticsObserver() {
    return FirebaseAnalyticsObserver(analytics: _firebaseAnalytics!);
  }

  /// Log a screen view event to both Firebase and Mixpanel
  void logScreenView(String screenName, {Map<String, dynamic>? properties}) {
    if (!_initialized) return;

    try {
      // Firebase Analytics
      _firebaseAnalytics?.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      );

      // Mixpanel
      _mixpanel?.track('Screen View', properties: {
        'screen_name': screenName,
        ...?properties,
      });

      debugPrint('📊 Screen View: $screenName');
    } catch (e) {
      debugPrint('❌ Failed to log screen view: $e');
    }
  }

  /// Log a custom event to both Firebase and Mixpanel
  void logEvent(String eventName, {Map<String, dynamic>? parameters}) {
    if (!_initialized) return;

    try {
      // Firebase Analytics - convert all values to supported types
      final firebaseParams = _sanitizeParameters(parameters);
      _firebaseAnalytics?.logEvent(
        name: eventName,
        parameters: firebaseParams,
      );

      // Mixpanel
      _mixpanel?.track(eventName, properties: parameters);

      debugPrint('📊 Event: $eventName ${parameters != null ? '- $parameters' : ''}');
    } catch (e) {
      debugPrint('❌ Failed to log event: $e');
    }
  }

  /// Log user login event
  void logLogin(String method, String userId, String role) {
    logEvent('login', parameters: {
      'method': method,
      'user_id': userId,
      'role': role,
    });
  }

  /// Log user logout event
  void logLogout(String userId) {
    logEvent('logout', parameters: {
      'user_id': userId,
    });
  }

  /// Set user ID for tracking
  void setUserId(String? userId) {
    if (!_initialized || userId == null) return;

    try {
      _firebaseAnalytics?.setUserId(id: userId);
      _mixpanel?.identify(userId);
      debugPrint('👤 User ID set: $userId');
    } catch (e) {
      debugPrint('❌ Failed to set user ID: $e');
    }
  }

  /// Set user properties for segmentation
  void setUserProperties(Map<String, dynamic> properties) {
    if (!_initialized) return;

    try {
      // Firebase - set individual properties
      properties.forEach((key, value) {
        _firebaseAnalytics?.setUserProperty(
          name: key,
          value: value?.toString(),
        );
      });

      // Mixpanel - set all properties at once
      properties.forEach((key, value) {
        _mixpanel?.getPeople().set(key, value?.toString() ?? '');
      });

      debugPrint('👤 User properties set: $properties');
    } catch (e) {
      debugPrint('❌ Failed to set user properties: $e');
    }
  }

  /// Log check-in event
  void logCheckIn(String userId, String location, bool isCheckIn) {
    logEvent(isCheckIn ? 'check_in' : 'check_out', parameters: {
      'user_id': userId,
      'location': location,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Log task event
  void logTaskEvent(String action, String taskId, String taskName) {
    logEvent('task_$action', parameters: {
      'task_id': taskId,
      'task_name': taskName,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Log attendance view
  void logAttendanceView(String userId, String date) {
    logEvent('view_attendance', parameters: {
      'user_id': userId,
      'date': date,
    });
  }

  /// Log AI report generation
  void logAIReport(String reportType, {Map<String, dynamic>? metadata}) {
    logEvent('ai_report_generated', parameters: {
      'report_type': reportType,
      ...?metadata,
    });
  }

  /// Log media capture (photo/video)
  void logMediaCapture(String mediaType, String context) {
    logEvent('media_capture', parameters: {
      'media_type': mediaType,
      'context': context,
    });
  }

  /// Log search events
  void logSearch(String query, String context) {
    logEvent('search', parameters: {
      'query': query,
      'context': context,
    });
  }

  /// Log share events
  void logShare(String contentType, String contentId) {
    logEvent('share', parameters: {
      'content_type': contentType,
      'content_id': contentId,
    });
  }

  /// Log error events
  void logError(String errorMessage, String context) {
    logEvent('error_occurred', parameters: {
      'error_message': errorMessage,
      'context': context,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Sanitize parameters for Firebase (string, int, double only)
  Map<String, Object>? _sanitizeParameters(Map<String, dynamic>? params) {
    if (params == null) return null;

    final sanitized = <String, Object>{};
    params.forEach((key, value) {
      if (value is String || value is int || value is double) {
        sanitized[key] = value;
      } else if (value != null) {
        sanitized[key] = value.toString();
      }
    });

    return sanitized.isEmpty ? null : sanitized;
  }

  /// Reset analytics (for logout)
  void reset() {
    if (!_initialized) return;

    try {
      _firebaseAnalytics?.setUserId(id: null);
      _mixpanel?.reset();
      debugPrint('🔄 Analytics reset');
    } catch (e) {
      debugPrint('❌ Failed to reset analytics: $e');
    }
  }
}
