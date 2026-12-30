import 'dart:convert';

import 'package:http/http.dart' as http;

class CloudinaryImageAsset {
  const CloudinaryImageAsset({required this.secureUrl, required this.publicId});

  final String secureUrl;
  final String publicId;
}

class CloudinaryImageUploader {
  CloudinaryImageUploader({http.Client? client})
    : _client = client ?? http.Client();

  static const _cloudName = String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
  static const _uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UNSIGNED_UPLOAD_PRESET',
  );
  static const _maxBytes = 10 * 1024 * 1024;

  final http.Client _client;

  bool get isConfigured => _cloudName.isNotEmpty && _uploadPreset.isNotEmpty;

  Future<CloudinaryImageAsset> uploadCarImage({
    required List<int> bytes,
    required String fileName,
  }) async {
    if (!isConfigured) {
      throw const CloudinaryUploadException(
        'Cloudinary is not configured. Add the cloud name and upload preset to the local run config.',
      );
    }
    if (bytes.isEmpty || bytes.length > _maxBytes) {
      throw const CloudinaryUploadException(
        'Choose an image smaller than 10 MB.',
      );
    }

    final extension = fileName.split('.').last.toLowerCase();
    if (!const {'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
      throw const CloudinaryUploadException(
        'Choose a JPG, PNG, or WebP image.',
      );
    }

    final request =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/$_cloudName/image/upload'),
          )
          ..fields['upload_preset'] = _uploadPreset
          ..fields['folder'] = 'car-rent/cars'
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: fileName),
          );

    try {
      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);
      final body = jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errorObject = body is Map<String, dynamic> ? body['error'] : null;
        final message = errorObject is Map<String, dynamic>
            ? errorObject['message']?.toString()
            : null;
        throw CloudinaryUploadException(
          message ?? 'Cloudinary could not upload this image.',
        );
      }
      if (body is! Map<String, dynamic> ||
          body['secure_url'] is! String ||
          body['public_id'] is! String) {
        throw const CloudinaryUploadException(
          'Cloudinary returned an incomplete image response.',
        );
      }
      return CloudinaryImageAsset(
        secureUrl: body['secure_url'] as String,
        publicId: body['public_id'] as String,
      );
    } on CloudinaryUploadException {
      rethrow;
    } catch (_) {
      throw const CloudinaryUploadException(
        'Image upload failed. Check the internet connection and try again.',
      );
    }
  }
}

class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}
