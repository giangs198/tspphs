import '../contracts/media_platform.dart';
import '../platform_capabilities.dart';
import '../platform_exceptions.dart';

class UnsupportedMediaProcessingPlatform implements MediaProcessingPlatform {
  const UnsupportedMediaProcessingPlatform();

  @override
  Future<String> applyWatermark({
    required String inputPath,
    required String outputPath,
    required int startedAtMs,
    required String trackingNumber,
    required String videoCodec,
    String recordingOrientation = 'portrait',
  }) {
    throw const CapabilityUnavailableException(
      PlatformCapability.videoWatermark,
      reason: 'Nền tảng này chưa hỗ trợ dấu thông tin video',
    );
  }

  @override
  Future<void> cancelWatermark() {
    throw const CapabilityUnavailableException(
      PlatformCapability.videoWatermark,
      reason: 'Nền tảng này chưa hỗ trợ dấu thông tin video',
    );
  }

  @override
  Future<String> exportRange({
    required String inputPath,
    required String outputPath,
    required int startMs,
    required int endMs,
    required bool passthrough,
  }) {
    throw const CapabilityUnavailableException(
      PlatformCapability.videoExport,
      reason: 'Nền tảng này chưa hỗ trợ chia sẻ đoạn cắt',
    );
  }

  @override
  Future<int> exportProgress() {
    throw const CapabilityUnavailableException(
      PlatformCapability.videoExport,
      reason: 'Nền tảng này chưa hỗ trợ chia sẻ đoạn cắt',
    );
  }
}

class UnsupportedSystemMediaPresenter implements SystemMediaPresenter {
  const UnsupportedSystemMediaPresenter();

  @override
  Future<String?> getVideoTrackMime(String path) => _unsupported();

  @override
  Future<SystemVideoDecodeSupport?> getVideoDecodeSupport() => _unsupported();

  @override
  Future<void> openWithSystemPlayer(String path) => _unsupported();

  @override
  Future<bool> supportsGalleryAutoBackup() async => false;

  @override
  Future<bool> requestGalleryWritePermission() async => false;

  @override
  Future<void> saveVideoToGallery(String path) {
    throw const CapabilityUnavailableException(
      PlatformCapability.saveVideoToGallery,
      reason: 'Nền tảng này chưa hỗ trợ lưu vào thư viện ảnh',
    );
  }

  Never _unsupported() {
    throw const CapabilityUnavailableException(
      PlatformCapability.systemVideoPlayer,
      reason: 'Nền tảng này chưa hỗ trợ trình phát hệ thống',
    );
  }
}

class UnsupportedAlertAudioSessionPlatform
    implements AlertAudioSessionPlatform {
  const UnsupportedAlertAudioSessionPlatform();

  @override
  Future<void> beginSession() => _unsupported();

  @override
  Future<void> endSession() => _unsupported();

  @override
  Future<void> disable() => _unsupported();

  @override
  Future<void> boost() => _unsupported();

  @override
  Future<void> dispose() async {}

  Never _unsupported() {
    throw const CapabilityUnavailableException(
      PlatformCapability.alertAudioSession,
      reason: 'Nền tảng này chưa hỗ trợ phiên âm thanh nhắc nhở',
    );
  }
}
