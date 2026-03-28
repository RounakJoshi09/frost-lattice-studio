# DownloadService - Reusable File Download Solution

## Overview
`DownloadService` is a reusable utility for downloading files in the app. It handles:
- ✅ Automatic permission management (no annoying popups on Android 10+)
- ✅ Downloads to the system Downloads folder (`/storage/emulated/0/Download/Eduwhiz`)
- ✅ Progress tracking
- ✅ Error handling
- ✅ File name sanitization

## Quick Start

### 1. Import the service
```dart
import 'package:infixedu/utils/DownloadService.dart';
```

### 2. Use it in your widget

#### Option A: Show dialog first (Recommended)
```dart
GestureDetector(
  onTap: () {
    DownloadService.showDownloadDialog(
      context: context,
      url: 'https://example.com/document.pdf',
      fileName: 'my_document',
      onDownloadComplete: (filePath) {
        print('File saved to: $filePath');
        // Optional: Open the file or show success message
      },
    );
  },
  child: Icon(Icons.download),
)
```

#### Option B: Direct download (No dialog)
```dart
ElevatedButton(
  onPressed: () async {
    await DownloadService.downloadFile(
      url: 'https://example.com/file.pdf',
      fileName: 'document',
      context: context,
      onProgress: (received, total) {
        final progress = (received / total * 100).toInt();
        print('Download progress: $progress%');
      },
      onSuccess: (filePath) {
        Utils.showToast('Download complete!');
      },
      onError: (error) {
        Utils.showToast('Download failed: $error');
      },
    );
  },
  child: Text('Download'),
)
```

## Real-World Examples

### Example 1: Homework Download
```dart
IconButton(
  icon: Icon(FontAwesomeIcons.download),
  onPressed: () {
    if (homework.attachmentUrl != null) {
      DownloadService.showDownloadDialog(
        context: context,
        url: InfixApi.root + homework.attachmentUrl!,
        fileName: homework.title ?? 'homework',
        onDownloadComplete: (filePath) {
          // Optionally open PDF viewer
          if (filePath.endsWith('.pdf')) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PDFViewer(filePath: filePath),
              ),
            );
          }
        },
      );
    } else {
      Utils.showToast('No file available');
    }
  },
)
```

### Example 2: Study Material Download
```dart
ListTile(
  title: Text(material.title),
  trailing: IconButton(
    icon: Icon(Icons.download),
    onPressed: () async {
      final success = await DownloadService.downloadFile(
        url: material.fileUrl,
        fileName: material.title,
        context: context,
        onSuccess: (filePath) {
          setState(() {
            material.localPath = filePath;
            material.isDownloaded = true;
          });
        },
      );
    },
  ),
)
```

### Example 3: Bulk Downloads
```dart
Future<void> downloadMultipleFiles(List<String> urls) async {
  for (int i = 0; i < urls.length; i++) {
    await DownloadService.downloadFile(
      url: urls[i],
      fileName: 'file_${i + 1}',
      context: context,
      onProgress: (received, total) {
        print('File ${i + 1}: ${(received / total * 100).toInt()}%');
      },
    );
  }
  Utils.showToast('All files downloaded!');
}
```

## API Reference

### `showDownloadDialog`
Shows a confirmation dialog before downloading.

**Parameters:**
- `context` (required): BuildContext
- `url` (required): The file URL to download
- `fileName` (required): Name for the downloaded file (extension added automatically)
- `onDownloadComplete`: Callback with file path when download succeeds

### `downloadFile`
Downloads a file directly without showing a dialog.

**Parameters:**
- `url` (required): The file URL to download
- `fileName` (required): Name for the downloaded file
- `context` (required): BuildContext
- `onProgress`: Callback with (received, total) bytes
- `onSuccess`: Callback with file path when complete
- `onError`: Callback with error message if failed

**Returns:** `Future<bool>` - true if successful, false otherwise

### `sanitizeFileName`
Cleans up a file name to be safe for the file system.

**Parameters:**
- `fileName`: The original file name

**Returns:** A sanitized file name with invalid characters replaced

## Migration Guide

### Old Code (Utils.downloadFile)
```dart
// ❌ Old way - causes permission popups
onTap: () {
  Utils.checkPermissions(context);
  Utils.showDownloadAlertDialog(context, 'Title', fileUrl);
}
```

### New Code (DownloadService)
```dart
// ✅ New way - no permission popups
onTap: () {
  DownloadService.showDownloadDialog(
    context: context,
    url: fileUrl,
    fileName: 'Title',
  );
}
```

## Download Location

Files are saved to:
- **Android**: `/storage/emulated/0/Download/Eduwhiz/`
- **iOS**: `Documents/Downloads/Eduwhiz/`

The folder is created automatically if it doesn't exist.

## Features

### ✅ Automatic Permission Handling
- Android 13+ (API 33+): No permissions needed (uses MediaStore)
- Android 10-12 (API 29-32): No permissions needed (uses Scoped Storage)
- Android 6-9 (API 23-28): Requests WRITE_EXTERNAL_STORAGE if needed
- **No annoying permission denied popups!**

### ✅ File Name Sanitization
Invalid characters are automatically replaced:
- `< > : " / \ | ? *` → `_`
- Multiple spaces → single underscore

### ✅ Progress Tracking
Monitor download progress in real-time with the `onProgress` callback.

### ✅ Error Handling
Graceful error handling with toast messages and optional error callbacks.

## Troubleshooting

**Q: Downloads fail silently**  
A: Check the URL is correct and accessible. Enable debug mode to see error messages in console.

**Q: Files not appearing in Downloads folder**  
A: The app creates a subfolder `/Eduwhiz`. Look for your files there.

**Q: Permission denied on old Android devices**  
A: Make sure your AndroidManifest.xml includes:
```xml
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

## Support

For issues or questions, check:
1. Console logs for error messages
2. File path in success callback
3. Network connectivity
4. URL validity
