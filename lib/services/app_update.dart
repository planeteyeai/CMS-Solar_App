import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

/// Installs a newer Play build inside the app. The user does not open the Play Store.
class AppUpdate {
  AppUpdate._();

  static Future<void> prompt({
    ScaffoldMessengerState? messenger,
    bool manual = false,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      if (manual) {
        _snack(messenger, 'Play updates are available on the Android app.');
      }
      return;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();

      // A download from an earlier open is waiting. Install it and reopen.
      if (info.installStatus == InstallStatus.downloaded) {
        await InAppUpdate.completeFlexibleUpdate();
        return;
      }

      final inProgress = info.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress;
      final available = info.updateAvailability ==
              UpdateAvailability.updateAvailable ||
          inProgress;
      if (!available) {
        if (manual) _snack(messenger, 'This app is already up to date.');
        return;
      }

      // Full-screen install inside the app, then Play reopens the new version.
      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }

      // Play only allows a background download. Start it, then install as soon
      // as the file is on the phone. No trip to the Play Store, no Restart tap.
      if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
      }
    } catch (_) {
      if (manual) {
        _snack(
          messenger,
          'Could not reach Play. The phone must have this app installed from Play.',
        );
      }
    }
  }

  static void _snack(ScaffoldMessengerState? messenger, String message) {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}
