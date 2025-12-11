import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/exceptions/api_exceptions.dart';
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
        final pptResponse = PptResponseModel.fromJson(response.data as Map<String, dynamic>);
        
        // Check for insufficient credits
        if (pptResponse.insufficientCredits) {
          throw InsufficientCreditsException(
            pptResponse.dataMessage ?? 'You have not enough credits, please upgrade your account'
          );
        }
        
        // Check if response is actually successful
        if (!pptResponse.success || pptResponse.url == null) {
          throw ApiException(
            pptResponse.dataMessage ?? 
            pptResponse.message ?? 
            'Failed to generate presentation'
          );
        }
        
        return pptResponse;
      } else {
        throw Exception('Failed to generate presentation: ${response.statusMessage}');
      }
    } on InsufficientCreditsException {
      rethrow; // Pass through insufficient credits exception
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
      if (e is InsufficientCreditsException) {
        rethrow;
      }
      throw Exception('An unexpected error occurred: $e');
    }
  }
}
