import 'package:equatable/equatable.dart';

class PptResponseModel extends Equatable {
  final bool success;
  final String? url;
  final String? message;
  final String? error;
  final bool insufficientCredits;
  final String? dataMessage; // Message from data.message field
  
  const PptResponseModel({
    required this.success,
    this.url,
    this.message,
    this.error,
    this.insufficientCredits = false,
    this.dataMessage,
  });
  
  factory PptResponseModel.fromJson(Map<String, dynamic> json) {
    // API returns "status": "success" or "status": "error"
    final status = json['status'] as String?;
    final isSuccess = status == 'success';
    
    // Check for insufficient credits in data.message
    final dataMessage = json['data']?['message'] as String?;
    final hasInsufficientCredits = dataMessage != null && 
        dataMessage.toLowerCase().contains('not enough credits');
    
    return PptResponseModel(
      success: isSuccess && !hasInsufficientCredits, // Not success if no credits
      url: json['data']?['url'] as String?,
      message: json['message'] as String?,
      error: json['error'] as String?,
      insufficientCredits: hasInsufficientCredits,
      dataMessage: dataMessage,
    );
  }
  
  @override
  List<Object?> get props => [success, url, message, error, insufficientCredits, dataMessage];
}
