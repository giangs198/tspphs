/// 摄像头工作能力模式。与 Kotlin 的 CameraCapabilityMode 保持一一对应。
enum CameraCapabilityMode {
  full,
  encoderAnalysis,
  alternating,
  unsupported,
  unverified;

  String get wireValue => switch (this) {
    CameraCapabilityMode.full => 'full',
    CameraCapabilityMode.encoderAnalysis => 'encoder_analysis',
    CameraCapabilityMode.alternating => 'alternating',
    CameraCapabilityMode.unsupported => 'unsupported',
    CameraCapabilityMode.unverified => 'unverified',
  };

  String get label => switch (this) {
    CameraCapabilityMode.full => 'Quét và xem trước',
    CameraCapabilityMode.encoderAnalysis => 'Không xem trước',
    CameraCapabilityMode.alternating => 'Không quét mã',
    CameraCapabilityMode.unsupported => 'Không hỗ trợ',
    CameraCapabilityMode.unverified => 'Chưa kiểm tra',
  };

  String get description => switch (this) {
    CameraCapabilityMode.full => 'Có thể xem trước và quét mã khi quay',
    CameraCapabilityMode.encoderAnalysis => 'Không cập nhật hình xem trước khi quay, vẫn quét mã bình thường',
    CameraCapabilityMode.alternating => 'Tạm dừng quét khi quay, tiếp tục khi hoàn tất đơn',
    CameraCapabilityMode.unsupported => 'Thiết bị không thể xem trước và quét đồng thời, chưa thể hoạt động',
    CameraCapabilityMode.unverified => 'Chưa kiểm tra, trước mắt dùng chế độ thông thường. Có thể nhấn Kiểm tra lại.',
  };

  static CameraCapabilityMode fromWire(Object? value) {
    final String normalized = '$value'.trim().toLowerCase();
    for (final CameraCapabilityMode mode in CameraCapabilityMode.values) {
      if (mode.wireValue == normalized) return mode;
    }
    return CameraCapabilityMode.unverified;
  }
}

/// 用户在设置里选择的摄像头工作模式。
///
/// 默认「扫码预览」：设备到底能不能同时预览、扫码和录像，只有真跑起来才知道，
/// 所以不做探测门禁。真跑不动时由原生降级，并把这一项在设置里临时灰掉。
enum CameraCapabilityPreference {
  full,
  encoderAnalysis,
  alternating;

  String get storageValue => switch (this) {
    CameraCapabilityPreference.full => 'full',
    CameraCapabilityPreference.encoderAnalysis => 'encoder_analysis',
    CameraCapabilityPreference.alternating => 'alternating',
  };

  /// 选择直接锁定的能力模式。
  CameraCapabilityMode get lockedMode => switch (this) {
    CameraCapabilityPreference.full => CameraCapabilityMode.full,
    CameraCapabilityPreference.encoderAnalysis =>
      CameraCapabilityMode.encoderAnalysis,
    CameraCapabilityPreference.alternating => CameraCapabilityMode.alternating,
  };

  String get label => switch (this) {
    CameraCapabilityPreference.full => CameraCapabilityMode.full.label,
    CameraCapabilityPreference.encoderAnalysis =>
      CameraCapabilityMode.encoderAnalysis.label,
    CameraCapabilityPreference.alternating =>
      CameraCapabilityMode.alternating.label,
  };

  String get description => switch (this) {
    CameraCapabilityPreference.full => CameraCapabilityMode.full.description,
    CameraCapabilityPreference.encoderAnalysis =>
      CameraCapabilityMode.encoderAnalysis.description,
    CameraCapabilityPreference.alternating =>
      CameraCapabilityMode.alternating.description,
  };
}

/// 读回工作模式设置；缺失或无法识别时回到默认的「扫码预览」。
CameraCapabilityPreference cameraCapabilityPreferenceFromStorage(Object? value) {
  final String normalized = '$value'.trim();
  for (final CameraCapabilityPreference preference
      in CameraCapabilityPreference.values) {
    if (preference.storageValue == normalized) return preference;
  }
  return CameraCapabilityPreference.full;
}
