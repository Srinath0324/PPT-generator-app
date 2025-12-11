import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/theme/app_colors.dart';

class PreviewPage extends StatefulWidget {
  final String pptUrl;
  
  const PreviewPage({
    super.key,
    required this.pptUrl,
  });
  
  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  
  Future<void> _downloadFile() async {
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });
    
    try {
      // Request storage permission based on Android version
      bool hasPermission = false;
      
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        
        if (androidInfo.version.sdkInt >= 33) {
          // Android 13+ - No storage permission needed for Downloads folder
          hasPermission = true;
        } else if (androidInfo.version.sdkInt >= 30) {
          // Android 11-12 - Check MANAGE_EXTERNAL_STORAGE or use scoped storage
          hasPermission = true; // Scoped storage doesn't need permission
        } else {
          // Android 10 and below - Request WRITE_EXTERNAL_STORAGE
          final status = await Permission.storage.request();
          hasPermission = status.isGranted;
        }
      } else {
        hasPermission = true; // iOS doesn't need permission for app documents
      }
      
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }
      
      // Create filename from URL or use timestamp
      final urlFileName = widget.pptUrl.split('/').last;
      String fileName = urlFileName.isNotEmpty && urlFileName.contains('.')
          ? urlFileName
          : 'presentation_${DateTime.now().millisecondsSinceEpoch}.pptx';
      
      // Ensure .pptx extension
      if (!fileName.toLowerCase().endsWith('.pptx') && !fileName.toLowerCase().endsWith('.ppt')) {
        fileName = '$fileName.pptx';
      }
      
      // Download file to temporary location first
      final response = await http.get(Uri.parse(widget.pptUrl));
      
      if (response.statusCode != 200) {
        throw Exception('Failed to download file: ${response.statusCode}');
      }
      
      String? savedPath;
      bool useShareToOpen = false;
      
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        
        if (androidInfo.version.sdkInt >= 29) {
          // Android 10+ - Save to app-specific external storage (accessible)
          // This avoids content URI issues with OpenFile
          final directory = await getExternalStorageDirectory();
          if (directory == null) {
            throw Exception('Could not access storage');
          }
          
          // Create MagicSlides folder in app-specific external storage
          final magicSlidesDir = Directory('${directory.path}/MagicSlides');
          if (!await magicSlidesDir.exists()) {
            await magicSlidesDir.create(recursive: true);
          }
          
          final filePath = '${magicSlidesDir.path}/$fileName';
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          savedPath = filePath;
          
          // Also try to copy to Downloads using flutter_file_dialog (optional, for user access)
          try {
            final params = SaveFileDialogParams(
              data: response.bodyBytes,
              fileName: fileName,
              mimeTypesFilter: ['application/vnd.openxmlformats-officedocument.presentationml.presentation'],
            );
            await FlutterFileDialog.saveFile(params: params);
          } catch (e) {
            // Ignore if user cancels the save dialog
          }
        } else {
          // Android 9 and below - Use legacy external storage
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            throw Exception('Storage permission denied');
          }
          
          final directory = Directory('/storage/emulated/0/Download/MagicSlides');
          if (!await directory.exists()) {
            await directory.create(recursive: true);
          }
          
          final filePath = '${directory.path}/$fileName';
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);
          savedPath = filePath;
        }
      } else {
        // iOS - save to app documents directory
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$fileName';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        savedPath = filePath;
      }
      
      
      setState(() {
        _isDownloading = false;
      });
      
      if (mounted && savedPath != null) {
        // Automatically try to open the file with explicit MIME type
        final openResult = await OpenFile.open(
          savedPath,
          type: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        );
        
        // Show success message based on open result
        if (mounted) {
          String locationMessage = Platform.isAndroid
              ? 'Downloaded successfully!\nSaved to Downloads folder'
              : 'Downloaded successfully!';
          
          if (openResult.type == ResultType.done) {
            // File opened successfully
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$locationMessage\nOpening presentation...'),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 2),
              ),
            );
          } else if (openResult.type == ResultType.noAppToOpen) {
            // No app found - show message with share option
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'File downloaded successfully!\n\n'
                  'No PowerPoint viewer found.\n'
                  'Please install Microsoft PowerPoint, Google Slides, or WPS Office to view the presentation.',
                ),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 6),
                action: SnackBarAction(
                  label: 'Share',
                  textColor: AppColors.textOnPrimary,
                  onPressed: () {
                    Share.shareXFiles([XFile(savedPath!)]);
                  },
                ),
              ),
            );
          } else if (openResult.type == ResultType.permissionDenied) {
            // Permission denied
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$locationMessage\n\nPermission denied to open file.'),
                backgroundColor: AppColors.warning,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Settings',
                  textColor: AppColors.textOnPrimary,
                  onPressed: () {
                    openAppSettings();
                  },
                ),
              ),
            );
          } else {
            // Other result (fileNotFound, error, etc.) - still show success with share option
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$locationMessage\n\nTap Share to open with another app.'),
                backgroundColor: AppColors.info,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Share',
                  textColor: AppColors.textOnPrimary,
                  onPressed: () {
                    Share.shareXFiles([XFile(savedPath!)]);
                  },
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });
      
      if (mounted) {
        String errorMessage = 'Download failed: $e';
        
        if (e.toString().contains('permission')) {
          errorMessage = 'Storage permission denied. Please grant permission in Settings.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
            action: e.toString().contains('permission')
                ? SnackBarAction(
                    label: 'Settings',
                    textColor: AppColors.textOnPrimary,
                    onPressed: () {
                      openAppSettings();
                    },
                  )
                : null,
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // Check if URL is PDF or PPTX
    final isPdf = widget.pptUrl.toLowerCase().endsWith('.pdf');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Presentation Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              Share.share(
                'Check out my presentation: ${widget.pptUrl}',
                subject: 'MagicSlides Presentation',
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Preview Area
          Expanded(
            child: isPdf
                ? SfPdfViewer.network(
                    widget.pptUrl,
                    onDocumentLoadFailed: (details) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to load PDF: ${details.error}'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    },
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.description,
                              size: 64,
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Presentation Ready!',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Your presentation has been generated successfully. Download it to view and edit.',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'File: ${widget.pptUrl.split('/').last}',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          
          // Download Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isDownloading)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(
                        value: _downloadProgress > 0 ? _downloadProgress : null,
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _downloadFile,
                      icon: Icon(
                        _isDownloading ? Icons.downloading : Icons.download,
                      ),
                      label: Text(
                        _isDownloading ? 'Downloading...' : 'Download Presentation',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
