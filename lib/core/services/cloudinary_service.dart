import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const String _cloudName = 'dhmycue7b';
  static const String _uploadPreset = 'vhzgpsx9';
  static const String _baseUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  final Dio _dio = Dio();
  final ImagePicker _imagePicker = ImagePicker();

  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw 'Không thể chọn ảnh từ thư viện: $e';
    }
  }

  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw 'Không thể chụp ảnh: $e';
    }
  }

  Future<String> uploadImage(File imageFile) async {
    try {
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename:
              'expense_receipt_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
        'upload_preset': _uploadPreset,
        'folder': 'expense_management',
      });

      Response response = await _dio.post(
        _baseUrl,
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      } else {
        throw 'Lỗi upload ảnh: ${response.statusMessage}';
      }
    } catch (e) {
      throw 'Không thể upload ảnh: $e';
    }
  }

  Future<void> deleteImage(String publicId) async {
    try {
      await _dio.delete(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/destroy',
        data: {'public_id': publicId},
      );
    } catch (e) {
      throw 'Không thể xóa ảnh: $e';
    }
  }

  String getTransformedImageUrl(
    String originalUrl, {
    int? width,
    int? height,
    String? format,
    int? quality,
  }) {
    if (width != null || height != null || format != null || quality != null) {
      String transformations = '';

      if (width != null || height != null) {
        transformations += 'w_$width,h_$height,c_fill/';
      }

      if (format != null) {
        transformations += 'f_$format/';
      }

      if (quality != null) {
        transformations += 'q_$quality/';
      }

      String baseUrl = originalUrl.substring(0, originalUrl.indexOf('/v'));
      String versionAndPath = originalUrl.substring(originalUrl.indexOf('/v'));
      return '$baseUrl/$transformations$versionAndPath';
    }

    return originalUrl;
  }

  Future<File?> showImagePickerDialog() async {
    throw UnimplementedError(
      'Implement showImagePickerDialog in your UI layer',
    );
  }
}
