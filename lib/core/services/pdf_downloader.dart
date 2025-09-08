import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> downloadPdf(BuildContext context, String url, String fileName) async {
  double progress = 0.0;
  late StateSetter setProgressDialogState;

  // Show progress dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          setProgressDialogState = setState;
          return AlertDialog(
            title: const Text("Downloading..."),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(value: progress),
                const SizedBox(height: 12),
                Text("${(progress * 100).toStringAsFixed(0)}%"),
              ],
            ),
          );
        },
      );
    },
  );

  try {
    String savePath = '';

    if (Platform.isAndroid) {
      // Request storage permission for Android
      var status = await Permission.storage.status;
      if (status.isDenied) {
        status = await Permission.storage.request();
      }
      
      // For Android 11+ (API 30+), we might need MANAGE_EXTERNAL_STORAGE
      if (status.isDenied || status.isPermanentlyDenied) {
        // Try alternative permission for newer Android versions
        var manageStatus = await Permission.manageExternalStorage.status;
        if (manageStatus.isDenied) {
          manageStatus = await Permission.manageExternalStorage.request();
        }
        
        if (manageStatus.isDenied || manageStatus.isPermanentlyDenied) {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Storage permission is required to download files"),
              action: SnackBarAction(
                label: "Settings",
                onPressed: openAppSettings,
              ),
            ),
          );
          return;
        }
      }

      // Try to get Downloads directory
      Directory? downloadsDir;
      
      // Method 1: Try to access public Downloads folder
      try {
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = Directory('/storage/emulated/0/Downloads');
        }
        
        // Test if we can write to Downloads folder
        if (!await downloadsDir.exists()) {
          throw Exception("Downloads folder not found");
        }
        
        // Test write permission by creating a temp file
        final testFile = File('${downloadsDir.path}/.test_write');
        await testFile.writeAsString('test');
        await testFile.delete();
        
        savePath = "${downloadsDir.path}/$fileName.pdf";
      } catch (e) {
        // Fallback to external storage directory
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final pdfDir = Directory('${externalDir.path}/Downloads');
          if (!await pdfDir.exists()) {
            await pdfDir.create(recursive: true);
          }
          savePath = "${pdfDir.path}/$fileName.pdf";
        } else {
          throw Exception("Could not access storage directory");
        }
      }

    } else if (Platform.isIOS) {
      // For iOS, save to Documents directory (accessible via Files app)
      final dir = await getApplicationDocumentsDirectory();
      savePath = "${dir.path}/$fileName.pdf";
      
    } else {
      // For desktop platforms
      final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      savePath = "${dir.path}/$fileName.pdf";
    }

    // Ensure the file name doesn't already exist (add number suffix if it does)
    String finalPath = savePath;
    int counter = 1;
    while (await File(finalPath).exists()) {
      String nameWithoutExtension = fileName.replaceAll('.pdf', '');
      finalPath = finalPath.replaceAll('$fileName.pdf', '${nameWithoutExtension}_$counter.pdf');
      counter++;
    }

    // Download file
    Dio dio = Dio();
    
    // Configure dio with timeout and other options
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(minutes: 5);
    
    await dio.download(
      url,
      finalPath,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          progress = received / total;
          setProgressDialogState(() {});
        }
      },
    );

    if (Navigator.canPop(context)) {
      Navigator.pop(context); // Close progress dialog
    }

    // Show success message with file location
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("PDF downloaded successfully!"),
            const SizedBox(height: 4),
            Text(
              "Location: $finalPath",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: "Open Folder",
          onPressed: () => _openFileLocation(finalPath),
        ),
      ),
    );

  } catch (e) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error downloading PDF: ${e.toString()}"),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }
}

// Helper function to open file location (optional)
Future<void> _openFileLocation(String path) async {
  try {
    if (Platform.isAndroid) {
      // You can use external packages like 'open_file' or 'file_manager' for this
      // For now, just show the path
      print("File saved at: $path");
    }
  } catch (e) {
    print("Could not open file location: $e");
  }
}

// Alternative method using external storage public directory (Android only)
Future<String?> getPublicDownloadsPath() async {
  if (!Platform.isAndroid) return null;
  
  try {
    // Common Android Downloads paths
    List<String> possiblePaths = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Downloads',
      '/sdcard/Download',
      '/sdcard/Downloads',
    ];
    
    for (String path in possiblePaths) {
      Directory dir = Directory(path);
      if (await dir.exists()) {
        return path;
      }
    }
    
    // If none found, return null
    return null;
  } catch (e) {
    return null;
  }
}