import 'package:flutter/material.dart';
import 'analytics_service.dart';

/// Custom navigation observer that automatically tracks screen views
/// whenever the user navigates to a new screen.
class AnalyticsNavigationObserver extends NavigatorObserver {
  final AnalyticsService _analytics = AnalyticsService.instance;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logScreenView(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _logScreenView(previousRoute);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _logScreenView(newRoute);
    }
  }

  void _logScreenView(Route<dynamic> route) {
    final screenName = route.settings.name ?? _extractScreenName(route);
    if (screenName.isNotEmpty) {
      _analytics.logScreenView(screenName, properties: {
        'route_type': route.runtimeType.toString(),
      });
    }
  }

  String _extractScreenName(Route<dynamic> route) {
    // Try to extract screen name from route
    final routeStr = route.toString();
    
    // Common Flutter route patterns
    if (routeStr.contains('MaterialPageRoute')) {
      return 'MaterialRoute';
    } else if (routeStr.contains('CupertinoPageRoute')) {
      return 'CupertinoRoute';
    }
    
    return 'UnknownScreen';
  }
}
