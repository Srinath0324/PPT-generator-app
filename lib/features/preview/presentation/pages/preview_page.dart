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
import '../../../../core/widgets/snackbar.dart';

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
            ModernSnackBar.show(
              context,
              message: '$locationMessage\nOpening presentation...',
              type: SnackBarType.success,
            );
          } else if (openResult.type == ResultType.noAppToOpen) {
            // No app found - show message with share option
            ModernSnackBar.show(
              context,
              message: 'File downloaded successfully!\n\nNo PowerPoint viewer found.\nPlease install Microsoft PowerPoint, Google Slides, or WPS Office.',
              type: SnackBarType.warning,
              actionLabel: 'Share',
              onActionPressed: () {
                Share.shareXFiles([XFile(savedPath!)]);
              },
              duration: const Duration(seconds: 6),
            );
          } else if (openResult.type == ResultType.permissionDenied) {
            // Permission denied
            ModernSnackBar.show(
              context,
              message: '$locationMessage\n\nPermission denied to open file.',
              type: SnackBarType.warning,
              actionLabel: 'Settings',
              onActionPressed: () {
                openAppSettings();
              },
              duration: const Duration(seconds: 4),
            );
          } else {
            // Other result - still show success with share option
            ModernSnackBar.show(
              context,
              message: '$locationMessage\n\nTap Share to open with another app.',
              type: SnackBarType.info,
              actionLabel: 'Share',
              onActionPressed: () {
                Share.shareXFiles([XFile(savedPath!)]);
              },
              duration: const Duration(seconds: 4),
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
        
        ModernSnackBar.show(
          context,
          message: errorMessage,
          type: SnackBarType.error,
          actionLabel: e.toString().contains('permission') ? 'Settings' : null,
          onActionPressed: e.toString().contains('permission')
              ? () {
                  openAppSettings();
                }
              : null,
          duration: const Duration(seconds: 5),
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
        title: const Text(
          'Presentation Preview',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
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
                      ModernSnackBar.show(
                        context,
                        message: 'Failed to load PDF: ${details.error}',
                        type: SnackBarType.error,
                      );
                    },
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.description,
                              size: 80,
                              color: AppColors.textOnAccent,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'Presentation Ready! 🎉',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your presentation has been generated successfully.\nDownload it to view and edit.',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'File: ${widget.pptUrl.split('/').last}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 48),
                          // CENTERED DOWNLOAD BUTTON
                          Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Column(
                              children: [
                                if (_isDownloading)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Column(
                                      children: [
                                        LinearProgressIndicator(
                                          value: _downloadProgress > 0 ? _downloadProgress : null,
                                          backgroundColor: AppColors.border,
                                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryDark),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Downloading...',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  height: 64,
                                  child: ElevatedButton(
                                    onPressed: _isDownloading ? null : _downloadFile,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accent,
                                      foregroundColor: AppColors.textOnAccent,
                                      elevation: 0,
                                      shadowColor: AppColors.accent.withOpacity(0.3),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _isDownloading ? Icons.downloading : Icons.download_rounded,
                                          size: 28,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          _isDownloading ? 'Downloading...' : 'Download Presentation',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
