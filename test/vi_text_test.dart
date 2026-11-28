import 'package:flutter_test/flutter_test.dart';
import 'package:packing_proof_mobile/app/vi_text.dart';
import 'package:packing_proof_mobile/models/recording_operation_mode.dart';

void main() {
  test('Native message display is localized without changing error code', () {
    expect(viDisplayMessage('camera_not_ready: 摄像头尚未准备完成'),
        'camera_not_ready: Camera chưa sẵn sàng');
    expect(viDisplayMessage('SPXVN123456'), 'SPXVN123456');
    expect(viNullableMessage(null), isNull);
  });
  test('Vietnamese display labels preserve storage and legacy parsing', () {
    expect(RecordingOperationMode.shipping.label, 'Gửi hàng');
    expect(RecordingOperationMode.returnGoods.label, 'Trả hàng');
    expect(RecordingOperationMode.returnGoods.storageValue, 'return');
    expect(recordingOperationModeFromStorage('退货'), RecordingOperationMode.returnGoods);
  });
}
