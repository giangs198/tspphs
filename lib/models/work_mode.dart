enum WorkMode { continuousScan, sameCodeStop }

extension WorkModeDetails on WorkMode {
  String get storageValue => switch (this) {
    WorkMode.continuousScan => 'continuousScan',
    WorkMode.sameCodeStop => 'sameCodeStop',
  };

  String get label => switch (this) {
    WorkMode.continuousScan => 'Quét liên tục',
    WorkMode.sameCodeStop => 'Quét lại để dừng',
  };

  String get description => switch (this) {
    WorkMode.continuousScan => 'Nhận diện mã vận đơn tiếp theo sẽ tự kết thúc đoạn trước và quay đoạn mới',
    WorkMode.sameCodeStop => 'Quét lại cùng mã vận đơn để dừng quay; mã khác không chuyển video',
  };
}

WorkMode workModeFromStorage(Object? value) {
  return WorkMode.values.firstWhere(
    (WorkMode mode) => mode.storageValue == value,
    orElse: () => WorkMode.continuousScan,
  );
}
