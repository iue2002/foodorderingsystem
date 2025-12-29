/// 网络配置
/// 
/// 使用说明：
/// 1. Web 浏览器环境：自动使用 localhost，无需修改
/// 2. 移动端/桌面端：设置 localIp 为你的电脑局域网 IP
/// 
/// 如何查看电脑的局域网 IP：
/// - Windows: 打开命令行，输入 ipconfig，查看 IPv4 地址（如 192.168.1.x）
/// - macOS/Linux: 打开终端，输入 ifconfig 或 ip addr

class AppConfig {
  /// 局域网 IP 地址（用于移动端/桌面端连接后端）
  /// 只需要修改这一个地方！
  static String localIp = '192.168.1.11';

  /// 后端端口
  static const int backendPort = 3000;

  /// 是否使用 HTTPS（生产环境建议开启）
  static const bool useHttps = false;

  /// 获取后端基础 URL
  static String getBackendUrl(bool isWeb) {
    if (isWeb) {
      // Web 环境始终使用 localhost
      return 'http://localhost:$backendPort';
    } else {
      // 移动端/桌面端使用局域网 IP
      final protocol = useHttps ? 'https' : 'http';
      return '$protocol://$localIp:$backendPort';
    }
  }

  /// 获取 API 基础 URL
  static String getApiBaseUrl(bool isWeb) {
    return '${getBackendUrl(isWeb)}/api';
  }

  /// 获取图片基础 URL
  static String getImageBaseUrl(bool isWeb) {
    return getBackendUrl(isWeb);
  }

  /// 获取图片的完整 URL
  static String getImageUrl(String? imagePath, bool isWeb) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return '';
    }

    final path = imagePath.trim().replaceAll('\\', '/');

    // 已是完整 URL 或 base64
    if (path.contains('://') || path.startsWith('data:image/')) {
      return path;
    }

    // 相对路径，拼接完整 URL
    final baseUrl = getImageBaseUrl(isWeb);
    
    // 若路径中包含 uploads/，截取 uploads 后拼接
    final uploadsIndex = path.indexOf('uploads/');
    if (uploadsIndex != -1) {
      final relativePath = path.substring(uploadsIndex);
      return '$baseUrl/$relativePath';
    }

    // 其他相对路径，补上 uploads 前缀
    final relativePath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl/uploads/$relativePath';
  }
}
