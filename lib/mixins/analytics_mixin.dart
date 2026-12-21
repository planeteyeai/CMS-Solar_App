import 'package:flutter/widgets.dart';
import '../services/analytics_service.dart';

/// Mixin to automatically track screen views when a screen is shown.
/// 
/// Usage:
/// ```dart
/// class MyScreen extends StatefulWidget {
///   @override
///   State<MyScreen> createState() => _MyScreenState();
/// }
/// 
/// class _MyScreenState extends State<MyScreen> with AnalyticsMixin {
///   @override
///   String get screenName => 'MyScreen';
///   
///   @override
///   void initState() {
///     super.initState();
///     trackScreenView(); // Call this in initState
///   }
/// }
/// ```
mixin AnalyticsMixin<T extends StatefulWidget> on State<T> {
  /// Override this to provide the screen name for analytics
  String get screenName;

  /// Optional: Provide additional properties to track with the screen view
  Map<String, dynamic>? get screenProperties => null;

  /// Track screen view - call this in initState()
  void trackScreenView() {
    AnalyticsService.instance.logScreenView(
      screenName,
      properties: screenProperties,
    );
  }

  /// Helper to track custom events from this screen
  void trackEvent(String eventName, {Map<String, dynamic>? parameters}) {
    AnalyticsService.instance.logEvent(
      eventName,
      parameters: {
        'screen': screenName,
        ...?parameters,
      },
    );
  }
}
