part of 'recordings_screen.dart';

class _OrderReceiverSettings extends StatelessWidget {
  const _OrderReceiverSettings({
    required this.snapshot,
    this.onRetry,
    this.speechEnabled,
    this.speechMasterEnabled = true,
    this.onSpeechChanged,
  });

  final OrderInfoReceiverSnapshot snapshot;
  final Future<void> Function()? onRetry;
  final bool? speechEnabled;
  final bool speechMasterEnabled;
  final ValueChanged<bool>? onSpeechChanged;

  bool get _hasSpeech => speechEnabled != null && onSpeechChanged != null;

  @override
  Widget build(BuildContext context) {
    final bool ready = snapshot.running && snapshot.url.isNotEmpty;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      key: const Key('order-receiver-settings'),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_hasSpeech) ...<Widget>[
            _OrderSpeechSettings(
              enabled: speechEnabled!,
              masterEnabled: speechMasterEnabled,
              onChanged: onSpeechChanged!,
            ),
            Divider(height: 1, thickness: 1, color: colors.outlineVariant),
          ],
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Nhận đơn hàng',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ready
                            ? colors.secondaryContainer
                            : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        ready ? 'Đang nhận' : 'Chưa chạy',
                        style: TextStyle(
                          color: ready
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ready
                      ? snapshot.url
                      : snapshot.errorMessage.isEmpty
                      ? 'Hãy kết nối Wi-Fi nội bộ rồi thử lại'
                      : viDisplayMessage(snapshot.errorMessage),
                  key: const Key('order-receiver-address'),
                  style: TextStyle(
                    color: ready ? colors.primary : colors.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Đặt địa chỉ theo dõi trong script Tampermonkey thành địa chỉ trên',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: ready
                            ? () async {
                                await Clipboard.setData(
                                  ClipboardData(text: snapshot.url),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Đã sao chép địa chỉ nhận')),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Sao chép địa chỉ'),
                      ),
                    ),
                    if (!ready && onRetry != null) ...<Widget>[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Thử lại'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
