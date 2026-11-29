import 'user_model.dart';

class CreateUserResponseModel {
  const CreateUserResponseModel({
    required this.success,
    required this.message,
    required this.user,
  });

  final bool success;
  final String message;
  final UserModel user;

  factory CreateUserResponseModel.fromJson(Map<String, dynamic> json) {
    return CreateUserResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      user: UserModel.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}
