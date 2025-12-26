import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'api.dart';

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
  /// [file] 文件（可以是 File 或 CroppedFile）
  /// [type] 上传类型
  static Future<String?> uploadImageFile(dynamic file, String type) async {
    try {
      // 转换 CroppedFile 为 File
      File? fileToUpload;
      if (file is CroppedFile) {
        fileToUpload = File(file.path);
      } else if (file is File) {
        fileToUpload = file;
      } else {
        throw Exception('不支持的文件类型');
      }

      final String url = await _uploadFile(fileToUpload!, type);
      return url;
    } catch (e) {
      throw Exception('图片上传失败: $e');
    }
  }

  /// 上传图片文件到服务器
  static Future<String> _uploadFile(File file, String type) async {
    final FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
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
        // 移除开头的斜杠并拼接URL
        final cleanUrl = relativeUrl.startsWith('/') ? relativeUrl.substring(1) : relativeUrl;
        // 从baseUrl中移除/api，因为uploads接口不在api下
        final base = ApiService.baseUrl.replaceAll('/api', '');
        return base.endsWith('/') ? base + cleanUrl : base + '/' + cleanUrl;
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
        // 移除开头的斜杠并拼接URL
        final cleanUrl = relativeUrl.startsWith('/') ? relativeUrl.substring(1) : relativeUrl;
        // 从baseUrl中移除/api，因为uploads接口不在api下
        final base = ApiService.baseUrl.replaceAll('/api', '');
        return base.endsWith('/') ? base + cleanUrl : base + '/' + cleanUrl;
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
