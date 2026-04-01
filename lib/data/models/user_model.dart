class UserModel {
  final String? token;
  final String? message;
  final bool isSuccess;
  final String? role;
  final Map<String, dynamic>? data;

  UserModel({
    this.token,
    this.message,
    this.isSuccess = false,
    this.role,
    this.data,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      token: json['token'],
      message: json['message'],
      isSuccess: json['status'] == 'success',
      role: json['data']?['role'],
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': isSuccess ? 'success' : 'failure',
      'message': message,
      'token': token,
      'data': data,
    };
  }
}
