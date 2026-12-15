import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import 'telemetry.dart';

/// Google Play in-app updates (Android only).
///
/// When a newer version is live on Google Play, the update downloads in the
/// background ("flexible" update) and the user is offered a restart once it
/// is ready. Releases you mark as high priority (4–5, set through the Play
/// Developer API) use the full-screen "immediate" flow instead.
///
/// Only works for installs from Google Play (including testing tracks);
/// for anything else the check fails quietly.
class AppUpdater {
  static bool _checking = false;
  static bool _flexibleStarted = false;

  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// Checks Google Play for an update. With [manual] true (user tapped
  /// "Check for updates"), it also reports "up to date" or errors.
  static Future<void> check(
    ScaffoldMessengerState messenger, {
    bool manual = false,
  }) async {
    if (!supported || _checking) return;
    _checking = true;
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.installStatus == InstallStatus.downloaded) {
        _offerRestart(messenger);
        return;
      }

      final available =
          info.updateAvailability == UpdateAvailability.updateAvailable ||
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;
      if (!available) {
        if (manual) _say(messenger, 'You have the latest version.');
        return;
      }

      final urgent =
          info.updatePriority >= 4 ||
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;
      if (urgent && info.immediateUpdateAllowed) {
        Telemetry.log('app_update', {'type': 'immediate'});
        await InAppUpdate.performImmediateUpdate();
        return;
      }

      if (info.flexibleUpdateAllowed && !_flexibleStarted) {
        _flexibleStarted = true;
        Telemetry.log('app_update', {'type': 'flexible'});
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          _offerRestart(messenger);
        } else {
          _flexibleStarted = false;
        }
      }
    } catch (e) {
      // Typical causes: not installed from Google Play, or offline.
      debugPrint('In-app update check failed: $e');
      if (manual) {
        _say(
          messenger,
          "Couldn't check for updates. Open Google Play to update the app.",
        );
      }
    } finally {
      _checking = false;
    }
  }

  static void _offerRestart(ScaffoldMessengerState messenger) {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(days: 1),
        content: const Text('An update is ready to install.'),
        action: SnackBarAction(
          label: 'Restart',
          onPressed: () => InAppUpdate.completeFlexibleUpdate().catchError(
            (Object e) => debugPrint('Completing update failed: $e'),
          ),
        ),
      ),
    );
  }

  static void _say(ScaffoldMessengerState messenger, String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
}
