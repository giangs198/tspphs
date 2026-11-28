enum SpeechPromptPriority { normal, warning }

enum SpeechPromptCue { none, remark, warning, industrial }

enum SpeechPrompt {
  shippingMode(
    text: 'Chế độ gửi hàng',
    assetName: 'shipping_mode.mp3',
    priority: SpeechPromptPriority.normal,
  ),
  returnMode(
    text: 'Chế độ trả hàng',
    assetName: 'return_mode.mp3',
    priority: SpeechPromptPriority.normal,
  ),
  recordingStarted(
    text: 'Bắt đầu quay',
    assetName: 'recording_started.mp3',
    priority: SpeechPromptPriority.normal,
  ),
  recordingStopped(
    text: 'Dừng quay',
    assetName: 'recording_stopped.mp3',
    priority: SpeechPromptPriority.normal,
  ),
  previewEnabled(
    text: 'Đã bật thông báo giọng nói',
    assetName: 'preview_enabled.mp3',
    priority: SpeechPromptPriority.normal,
  ),
  testOrderReceived(
    text: 'Đã nhận đơn hàng thử nghiệm',
    assetName: 'test_order_received.mp3',
    priority: SpeechPromptPriority.normal,
    cue: SpeechPromptCue.remark,
  ),
  duplicateOrderWarning(
    text: 'Cảnh báo, trùng mã vận đơn, vui lòng xác nhận',
    assetName: 'duplicate_order_warning.mp3',
    priority: SpeechPromptPriority.warning,
    cue: SpeechPromptCue.warning,
  ),
  invalidTrackingNumber(
    text: 'Mã vận đơn không hợp lệ, đã chặn',
    assetName: 'invalid_tracking_number.mp3',
    priority: SpeechPromptPriority.warning,
    cue: SpeechPromptCue.warning,
  ),
  trackingNumberMismatch(
    text: 'Mã vận đơn không khớp, tiếp tục quay',
    assetName: 'tracking_number_mismatch.mp3',
    priority: SpeechPromptPriority.warning,
    cue: SpeechPromptCue.warning,
  ),
  cameraNotReady(
    text: 'Camera chưa sẵn sàng',
    assetName: 'camera_not_ready.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  cameraNotFound(
    text: 'Không tìm thấy camera',
    assetName: 'camera_not_found.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  permissionRequired(
    text: 'Cần quyền camera và micrô',
    assetName: 'permission_required.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  recordingFailed(
    text: 'Không thể bắt đầu quay, hãy hướng lại vào mã vận đơn',
    assetName: 'recording_failed.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  audioRecordingFailed(
    text: 'Ghi âm bất thường',
    assetName: 'audio_recording_failed.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  microphoneBusy(
    text: 'Micrô đang bận. Hãy đóng ứng dụng đang dùng micrô rồi thử lại.',
    assetName: 'microphone_busy.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  videoFileCreateFailed(
    text: 'Tạo tệp video thất bại',
    assetName: 'video_file_create_failed.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  segmentSaveFailed(
    text: 'Lưu đoạn video thất bại',
    assetName: 'segment_save_failed.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  recordingSaveFailed(
    text: 'Lưu video thất bại, không chuyển ứng dụng hoặc khóa màn hình rồi thử lại',
    assetName: 'recording_save_failed.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  storageInsufficient(
    text: 'Không đủ dung lượng dự trữ, hãy dọn bộ nhớ hoặc kết nối PC để sao lưu',
    assetName: 'storage_insufficient.mp3',
    priority: SpeechPromptPriority.warning,
  ),
  cameraDisconnected(
    text: 'Camera đã mất kết nối',
    assetName: 'camera_disconnected.mp3',
    priority: SpeechPromptPriority.warning,
  );

  const SpeechPrompt({
    required this.text,
    required this.assetName,
    required this.priority,
    this.cue = SpeechPromptCue.none,
  });

  static const String normalVoice = 'vi+f2';
  static const String warningVoice = 'vi';
  static const String assetDirectory = 'assets/audio/tts';

  final String text;
  final String assetName;
  final SpeechPromptPriority priority;
  final SpeechPromptCue cue;

  String get voice =>
      priority == SpeechPromptPriority.warning ? warningVoice : normalVoice;
  String get assetPath => '$assetDirectory/$assetName';
  String get audioPlayerAssetPath => 'audio/tts/$assetName';
}
