import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/utils/Utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Cross-platform app update service supporting both Android and iOS
/// 
/// Android: Uses Google Play In-App Updates API for seamless updates
/// iOS: Checks App Store version and redirects users to update
/// 
/// Usage:
/// ```dart
/// await AppUpdateService.checkAndUpdate(context);
/// ```
class AppUpdateService {
  
  /// Check for app updates and prompt user if available
  /// 
  /// [context] - BuildContext for showing dialogs (optional for Android)
  /// [showNoUpdateDialog] - Show message when no update is available
  static Future<void> checkAndUpdate(
    BuildContext? context, {
    bool showNoUpdateDialog = false,
  }) async {
    if (Platform.isAndroid) {
      await _checkAndroidUpdate(context, showNoUpdateDialog);
    } else if (Platform.isIOS) {
      if (context != null) {
        await _checkIOSUpdate(context, showNoUpdateDialog);
      }
    }
  }

  /// Android-specific update using Google Play In-App Updates
  static Future<void> _checkAndroidUpdate(
    BuildContext? context,
    bool showNoUpdateDialog,
  ) async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        // Immediate update (forces user to update)
        if (updateInfo.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          if (result == AppUpdateResult.success) {
            Utils.showToast('App Updated Successfully');
          }
        } 
        // Flexible update (allows user to continue using app)
        else if (updateInfo.flexibleUpdateAllowed) {
          final result = await InAppUpdate.startFlexibleUpdate();
          if (result == AppUpdateResult.success) {
            Utils.showToast('Update downloaded. Installing...');
            await InAppUpdate.completeFlexibleUpdate();
          }
        }
      } else if (showNoUpdateDialog) {
        Utils.showToast('App is up to date');
      }
    } catch (e) {
      debugPrint('Android update check error: $e');
    }
  }

  /// iOS-specific update check and App Store redirect
  static Future<void> _checkIOSUpdate(
    BuildContext context,
    bool showNoUpdateDialog,
  ) async {
    try {
      // Get current app version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      
      // TODO: Replace with your actual App Store ID
      // You can find it in App Store Connect or the app's App Store URL
      const appStoreId = 'YOUR_APP_STORE_ID'; // e.g., '123456789'
      
      // Check App Store version via iTunes Lookup API
      final latestVersion = await _getLatestIOSVersion(appStoreId);
      
      if (latestVersion != null && _isUpdateAvailable(currentVersion, latestVersion)) {
        _showIOSUpdateDialog(context, currentVersion, latestVersion, appStoreId);
      } else if (showNoUpdateDialog) {
        Utils.showToast('App is up to date');
      }
    } catch (e) {
      debugPrint('iOS update check error: $e');
    }
  }

  /// Fetch latest iOS app version from App Store
  static Future<String?> _getLatestIOSVersion(String appStoreId) async {
    try {
      // Skip if placeholder ID is being used
      if (appStoreId == 'YOUR_APP_STORE_ID') {
        debugPrint('App Store ID not configured. Skipping iOS update check.');
        return null;
      }
      
      // Query iTunes Lookup API
      final response = await http.get(
        Uri.parse('https://itunes.apple.com/lookup?id=$appStoreId'),
      ).timeout(Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['resultCount'] > 0) {
          final version = data['results'][0]['version'];
          debugPrint('Latest App Store version: $version');
          return version;
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('Error fetching iOS version: $e');
      return null;
    }
  }

  /// Compare version strings (e.g., "2.6.5" vs "2.7.0")
  static bool _isUpdateAvailable(String current, String latest) {
    final currentParts = current.split('.').map(int.parse).toList();
    final latestParts = latest.split('.').map(int.parse).toList();
    
    for (int i = 0; i < 3; i++) {
      final currentPart = i < currentParts.length ? currentParts[i] : 0;
      final latestPart = i < latestParts.length ? latestParts[i] : 0;
      
      if (latestPart > currentPart) return true;
      if (latestPart < currentPart) return false;
    }
    
    return false;
  }

  /// Show iOS update dialog with App Store link
  static void _showIOSUpdateDialog(
    BuildContext context,
    String currentVersion,
    String latestVersion,
    String appStoreId,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Update Available',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Color(0xFF415094),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('A new version of Eduwhiz is available!'),
              SizedBox(height: 12),
              Text(
                'Current version: $currentVersion',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              Text(
                'Latest version: $latestVersion',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Please update to enjoy the latest features and improvements.',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Later'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _openAppStore(appStoreId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF415094),
              ),
              child: Text('Update Now'),
            ),
          ],
        );
      },
    );
  }

  /// Open App Store to app's page
  static Future<void> _openAppStore(String appStoreId) async {
    final url = 'https://apps.apple.com/app/id$appStoreId';
    
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      } else {
        Utils.showToast('Cannot open App Store');
      }
    } catch (e) {
      debugPrint('Error opening App Store: $e');
      Utils.showToast('Error opening App Store');
    }
  }

  /// Manual update check (for settings page)
  static Future<void> checkForUpdatesManually(BuildContext context) async {
    Utils.showToast('Checking for updates...');
    await checkAndUpdate(context, showNoUpdateDialog: true);
  }
}
