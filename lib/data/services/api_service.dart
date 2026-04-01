import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:advocacy/constants/API\'s_constant.dart';
import 'package:advocacy/data/models/user_model.dart';
import 'package:advocacy/data/services/token_service.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:advocacy/data/models/service_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as http;
import 'package:advocacy/data/models/subscription_model.dart';

class ApiService {
  final http.Client _client = http.Client();
  final TokenService _tokenService = TokenService();

  Map<String, String> get _headers {
    final token = _tokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<UserModel> signUp(String email, String password, String role) async {
    try {
      final response = await _client.post(
        Uri.parse(APIConstants.registerEndpoint),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'email': email, 'password': password, 'role': role},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return UserModel.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to sign up');
      }
    } catch (e) {
      throw Exception('Error during sign up: $e');
    }
  }

  Future<UserModel> sendOTP(String email) async {
    try {
      final response = await _client.post(
        Uri.parse(APIConstants.sendOTP),
        headers: _headers,
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return UserModel.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      throw Exception('Error sending OTP: $e');
    }
  }

  Future<UserModel> verifyOTP(String email, String otp) async {
    try {
      final response = await _client.post(
        Uri.parse(APIConstants.verifyOTP),
        headers: _headers,
        body: json.encode({'email': email, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return UserModel.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      throw Exception('Error verifying OTP: $e');
    }
  }

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _client.post(
        Uri.parse(APIConstants.loginEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final userModel = UserModel.fromJson(responseData);

        // Save token if available
        if (userModel.token != null) {
          await _tokenService.saveToken(userModel.token!);
        }

        return userModel;
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to login');
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  Future<Map<String, dynamic>> updatePersonalDetails({
    required String fullName,
    required String cprNumber,
    required String passportNumber,
    required String address,
    required String nationality,
  }) async {
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse(APIConstants.personalDetails),
      );

      // Add token to headers
      final token = _tokenService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields.addAll({
        'fullName': fullName,
        'CPRNumber': cprNumber,
        'passportNumber': passportNumber,
        'address': address,
        'nationality': nationality,
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData;
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'Failed to update personal details',
        );
      }
    } catch (e) {
      throw Exception('Error updating personal details: $e');
    }
  }

  Future<Uint8List> _compressImage(File file) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw Exception('Failed to decode image');
    }

    // Resize image to max 800x800
    var resized = image;
    if (image.width > 800 || image.height > 800) {
      resized = img.copyResize(
        image,
        width: image.width > image.height ? 800 : null,
        height: image.height > image.width ? 800 : null,
      );
    }

    // Encode as JPEG with 50% quality
    return Uint8List.fromList(img.encodeJpg(resized, quality: 50));
  }

  Future<Map<String, dynamic>> uploadDocuments({
    required File cprFrontSide,
    File? cprBackSide,
    File? cprReader,
    required File passport,
  }) async {
    try {
      debugPrint('Creating multipart request...');
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse(APIConstants.uploadDocuments),
      );

      // Add token to headers
      final token = _tokenService.getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        debugPrint('Token added to headers: Bearer $token');
      } else {
        throw Exception('No authentication token found');
      }

      // Add files to the request
      debugPrint('Adding files to request...');

      // Add CPR Front Side
      final cprFrontBytes = await cprFrontSide.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'CPRFrontSide',
          cprFrontBytes,
          filename: 'cpr_front.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      // Add CPR Back Side if available
      if (cprBackSide != null) {
        final cprBackBytes = await cprBackSide.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'CPRBackSide',
            cprBackBytes,
            filename: 'cpr_back.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      // Add Passport
      final passportBytes = await passport.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'passport',
          passportBytes,
          filename: 'passport.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      // Add CPR Reader if available
      if (cprReader != null) {
        final cprReaderBytes = await cprReader.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'CPRReader',
            cprReaderBytes,
            filename: 'cpr_reader.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      debugPrint('Sending request...');
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return responseData;
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to upload documents',
          );
        }
      } else {
        throw Exception('Failed to upload documents: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error uploading documents: $e');
      throw Exception('Error uploading documents: $e');
    }
  }

  Future<Map<String, dynamic>> getGovernmentServices(int subCategoryId) async {
    try {
      final uri = Uri.parse(
        APIConstants.governmentServicesEndpoint,
      ).replace(queryParameters: {'subCategoryId': subCategoryId.toString()});

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to fetch services');
      }
    } catch (e) {
      throw Exception('Error fetching government services: $e');
    }
  }

  Future<ServiceModel> getServiceDetails(String serviceId) async {
    try {
      final uri = Uri.parse(
        APIConstants.serviceDetailsEndpoint,
      ).replace(queryParameters: {'id': serviceId});

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
          return ServiceModel.fromJson(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch service details',
          );
        }
      } else {
        throw Exception('Failed to fetch service details');
      }
    } catch (e) {
      throw Exception('Error fetching service details: $e');
    }
  }

  Future<Map<String, dynamic>> getUserDetails() async {
    try {
      final response = await _client.get(
        Uri.parse(APIConstants.userDetailsEndpoint),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch user details',
          );
        }
      } else {
        throw Exception('Failed to fetch user details');
      }
    } catch (e) {
      throw Exception('Error fetching user details: $e');
    }
  }

  Future<List<SubscriptionModel>> getSubscriptions() async {
    try {
      final response = await _client.get(
        Uri.parse(APIConstants.subscriptionEndpoint),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
          final List<dynamic> subscriptionsData = responseData['data'];
          return subscriptionsData
              .map((data) => SubscriptionModel.fromJson(data))
              .toList();
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch subscriptions',
          );
        }
      } else {
        throw Exception('Failed to fetch subscriptions');
      }
    } catch (e) {
      throw Exception('Error fetching subscriptions: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await _client.get(
        Uri.parse('${APIConstants.baseUrl}category/getAll'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch categories',
          );
        }
      } else {
        throw Exception('Failed to fetch categories');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getSubCategories(int categoryId) async {
    try {
      final uri = Uri.parse(
        '${APIConstants.baseUrl}subCategory/getAll?categoryId=$categoryId',
      );
      final response = await _client.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(
            responseData['message'] ?? 'Failed to fetch subcategories',
          );
        }
      } else {
        throw Exception('Failed to fetch subcategories');
      }
    } catch (e) {
      throw Exception('Error fetching subcategories: $e');
    }
  }
}
