import '../contracts/thumbnail_platform.dart';
import '../platform_capabilities.dart';
import '../platform_exceptions.dart';

class UnsupportedThumbnailPlatform implements ThumbnailPlatform {
  const UnsupportedThumbnailPlatform();

  @override
  Future<String?> generate(String filePath) {
    throw const CapabilityUnavailableException(
      PlatformCapability.recordingThumbnail,
      reason: 'Nền tảng này chưa hỗ trợ tạo ảnh xem trước video',
    );
  }
}
