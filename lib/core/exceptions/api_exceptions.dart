class InsufficientCreditsException implements Exception {
  final String message;
  
  InsufficientCreditsException([this.message = 'You have not enough credits, please upgrade your account']);
  
  @override
  String toString() => message;
}

class InvalidCredentialsException implements Exception {
  final String message;
  
  InvalidCredentialsException([this.message = 'Invalid email or access ID']);
  
  @override
  String toString() => message;
}

class ApiException implements Exception {
  final String message;
  
  ApiException(this.message);
  
  @override
  String toString() => message;
}
