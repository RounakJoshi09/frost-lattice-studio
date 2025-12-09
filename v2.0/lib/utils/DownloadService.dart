import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:infixedu/utils/Utils.dart';

/// A reusable service for downloading files to the device's Downloads folder.
/// 
/// Features:
/// - Automatic permission handling (no popups on Android 10+)
/// - Downloads to /storage/emulated/0/Download/Eduwhiz on Android
/// - Progress tracking support
/// - Success/error callbacks
/// - File name sanitization
/// 
/// Usage:
/// ```dart
/// // Simple download with dialog
/// DownloadService.showDownloadDialog(
///   context: context,
///   url: 'https://example.com/file.pdf',
///   fileName: 'document',
///   onDownloadComplete: (filePath) {
///     print('Downloaded to: $filePath');
///   },
/// );
/// 
/// // Direct download without dialog
/// await DownloadService.downloadFile(
///   url: 'https://example.com/file.pdf',
///   fileName: 'document',
///   context: context,
///   onProgress: (received, total) {
///     print('Progress: ${(received / total * 100).toInt()}%');
///   },
///   onSuccess: (filePath) {
///     print('Downloaded to: $filePath');
///   },
/// );
/// ```
class DownloadService {
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      return true;
    }
    return true;
  }

  static Future<String> getDownloadPath() async {
    if (Platform.isAndroid) {
      return '/storage/emulated/0/Download/Eduwhiz';
    } else {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/Downloads/Eduwhiz';
    }
  }

  static Future<bool> downloadFile({
    required String url,
    required String fileName,
    required BuildContext context,
    Function(int, int)? onProgress,
    Function(String)? onSuccess,
    Function(String)? onError,
  }) async {
    try {
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        Utils.showToast('Storage permission is required');
        if (onError != null) onError('Permission denied');
        return false;
      }

      final downloadPath = await getDownloadPath();
      final directory = Directory(downloadPath);
      
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final fileExtension = url.substring(url.lastIndexOf('.'));
      final fullFileName = fileName.endsWith(fileExtension) 
          ? fileName 
          : '$fileName$fileExtension';
      final filePath = '$downloadPath/$fullFileName';

      Utils.showToast('Downloading...');

      Dio dio = Dio();
      await dio.download(
        url,
        filePath,
        options: Options(
          headers: {HttpHeaders.acceptEncodingHeader: '*'},
          receiveTimeout: const Duration(minutes: 5),
          sendTimeout: const Duration(minutes: 5),
        ),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toInt();
            debugPrint('Download progress: $progress%');
            if (onProgress != null) {
              onProgress(received, total);
            }
          }
        },
      );

      Utils.showToast('Download completed!');
      debugPrint('File downloaded to: $filePath');
      
      if (onSuccess != null) onSuccess(filePath);
      return true;
    } catch (e) {
      debugPrint('Download error: $e');
      Utils.showToast('Download failed');
      if (onError != null) onError(e.toString());
      return false;
    }
  }

  static String sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();
  }

  static Future<void> showDownloadDialog({
    required BuildContext context,
    required String url,
    required String fileName,
    Function(String)? onDownloadComplete,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Download',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          content: Text('Would you like to download this file?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Download'),
              onPressed: () async {
                Navigator.of(context).pop();
                final sanitizedFileName = sanitizeFileName(fileName);
                
                await downloadFile(
                  url: url,
                  fileName: sanitizedFileName,
                  context: context,
                  onSuccess: (filePath) {
                    if (onDownloadComplete != null) {
                      onDownloadComplete(filePath);
                    }
                  },
                  onError: (error) {
                    debugPrint('Download error: $error');
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
