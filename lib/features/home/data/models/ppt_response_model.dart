import 'package:equatable/equatable.dart';

class PptResponseModel extends Equatable {
  final bool success;
  final String? url;
  final String? message;
  final String? error;
  
  const PptResponseModel({
    required this.success,
    this.url,
    this.message,
    this.error,
  });
  
  factory PptResponseModel.fromJson(Map<String, dynamic> json) {
    // API returns "status": "success" or "status": "error"
    final status = json['status'] as String?;
    final isSuccess = status == 'success';
    
    return PptResponseModel(
      success: isSuccess,
      url: json['data']?['url'] as String?,
      message: json['message'] as String?,
      error: json['error'] as String?,
    );
  }
  
  @override
  List<Object?> get props => [success, url, message, error];
}
