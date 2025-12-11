import 'package:equatable/equatable.dart';

class CredentialsModel extends Equatable {
  final String email;
  final String accessId;
  
  const CredentialsModel({
    required this.email,
    required this.accessId,
  });
  
  factory CredentialsModel.fromJson(Map<String, dynamic> json) {
    return CredentialsModel(
      email: json['email'] as String,
      accessId: json['accessId'] as String,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'accessId': accessId,
    };
  }
  
  @override
  List<Object?> get props => [email, accessId];
}
