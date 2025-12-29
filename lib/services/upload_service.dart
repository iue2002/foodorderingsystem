import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'api.dart';
import '../config/app_config.dart';

class UploadService {
  static final ImagePicker _picker = ImagePicker();

  /// 选择图片并上传
  /// [type] 上传类型: 'dishes' | 'avatars' | 'shops'
  /// [source] 图片来源: ImageSource.gallery 或 ImageSource.camera
  static Future<String?> pickAndUploadImage({
    required String type,
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image == null) {
        return null;
      }

      final String url = await _uploadImage(image, type);
      return url;
    } catch (e) {
      throw Exception('图片上传失败: $e');
    }
  }

  /// 直接上传文件（用于裁剪后的图片）
  /// [file] 文件（可以是 File、CroppedFile 或 XFile）
  /// [type] 上传类型
  static Future<String?> uploadImageFile(dynamic file, String type) async {
    print('=== uploadImageFile 接收到的文件类型: ${file.runtimeType} ===');

    try {
      if (file is XFile) {
        return await _uploadXFile(file, type);
      } else if (file is CroppedFile) {
        return await _uploadCroppedFile(file, type);
      } else if (file is File) {
        return await _uploadFile(file, type);
      } else {
        print('=== 不支持的文件类型: ${file.runtimeType} ===');
        throw Exception('不支持的文件类型');
      }
    } catch (e) {
      throw Exception('图片上传失败: $e');
    }
  }

  /// 上传 XFile（支持 Web 和移动端）
  static Future<String> _uploadXFile(XFile file, String type) async {
    print('=== 上传 XFile: ${file.name} ===');
    print('isWeb: $kIsWeb');

    final bytes = await file.readAsBytes();
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: file.name,
      ),
      'type': type,
    });

    return await _uploadToServer(formData, type);
  }

  /// 上传 CroppedFile（仅移动端）
  static Future<String> _uploadCroppedFile(CroppedFile file, String type) async {
    print('=== 上传 CroppedFile: ${file.path} ===');

    final bytes = await file.readAsBytes();
    final filename = file.path.split('/').last;

    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
      ),
      'type': type,
    });

    return await _uploadToServer(formData, type);
  }

  /// 上传图片文件到服务器（仅移动端）
  static Future<String> _uploadFile(File file, String type) async {
    print('=== 上传 File: ${file.path} ===');

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      'type': type,
    });

    return await _uploadToServer(formData, type);
  }

  /// 统一的上传方法
  static Future<String> _uploadToServer(FormData formData, String type) async {
    print('=== 开始上传到服务器 ===');
    print('类型: $type');
    print('isWeb: $kIsWeb');
    print('API baseUrl: ${ApiService.baseUrl}');

    try {
      final Response response = await ApiService.dio.post(
        '/upload',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      print('响应状态码: ${response.statusCode}');
      print('响应数据: ${response.data}');

      if (response.data['ok'] == true) {
        final String relativeUrl = response.data['data']['url'];
        print('相对URL: $relativeUrl');
        // 使用 AppConfig 处理图片 URL
        final fullUrl = AppConfig.getImageUrl(relativeUrl, kIsWeb);
        print('完整URL: $fullUrl');
        return fullUrl;
      } else {
        final errorMsg = response.data['error'] ?? '上传失败';
        print('上传失败: $errorMsg');
        throw Exception(errorMsg);
      }
    } on DioException catch (e) {
      print('DioException: ${e.type}');
      print('错误消息: ${e.message}');
      if (e.response != null) {
        print('响应错误: ${e.response?.data}');
        throw Exception(e.response?.data['error'] ?? '上传失败');
      }
      throw Exception('网络错误: $e');
    }
  }

  /// 上传图片到服务器
  static Future<String> _uploadImage(XFile image, String type) async {
    final File file = File(image.path);
    final String fileName = image.name;

    final FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      ),
      'type': type,
    });

    try {
      final Response response = await ApiService.dio.post(
        '/upload',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.data['ok'] == true) {
        final String relativeUrl = response.data['data']['url'];
        // 使用 AppConfig 处理图片 URL
        return AppConfig.getImageUrl(relativeUrl, kIsWeb);
      } else {
        throw Exception(response.data['error'] ?? '上传失败');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data['error'] ?? '上传失败');
      }
      throw Exception('网络错误: $e');
    }
  }
}
