class RegistrationModel {
  final bool success;
  final String message;
  final String? token;
  final String? recruiterToken;

  RegistrationModel({
    required this.success,
    required this.message,
    this.token,
    this.recruiterToken,
  });

  factory RegistrationModel.fromMap(Map<String, dynamic> json) {
    return RegistrationModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: json['token'],
    );
  }
}
