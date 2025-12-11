import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/ppt_request_model.dart';
import '../models/ppt_response_model.dart';

class MagicSlidesApiDataSource {
  final ApiClient _apiClient;
  
  MagicSlidesApiDataSource(this._apiClient);
  
  Future<PptResponseModel> generatePresentation(
    PptRequestModel request,
  ) async {
    try {
      final response = await _apiClient.post(
        AppConstants.magicSlidesApiUrl,
        data: request.toJson(),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return PptResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to generate presentation: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          throw Exception(
            errorData['message'] ?? 
            errorData['error'] ?? 
            'Failed to generate presentation'
          );
        }
      }
      
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Request timeout. Please try again.');
      }
      
      if (e.type == DioExceptionType.connectionError) {
        throw Exception('No internet connection. Please check your network.');
      }
      
      throw Exception('Failed to generate presentation: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
