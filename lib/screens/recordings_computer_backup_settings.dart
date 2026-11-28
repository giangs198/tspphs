part of 'recordings_screen.dart';

class _ComputerBackupSettings extends StatelessWidget {
  const _ComputerBackupSettings({
    required this.snapshot,
    required this.allBackedUp,
    required this.remainingBackupCount,
    required this.onConnect,
    this.onAutoChanged,
    this.onBackupNow,
    this.onDisconnect,
    this.onRetryConnection,
    this.onRetry,
    required this.unbackedRetention,
    required this.backedRetention,
    required this.onUnbackedRetentionChanged,
    required this.onBackedRetentionChanged,
    this.showRetention = true,
    this.discovery = const LanBackupDiscoverySnapshot(),
    this.onSearchHosts,
    this.onSelectHost,
    this.onRequestApproval,
    this.onCancelApproval,
  });

  final LanBackupSnapshot snapshot;
  final bool allBackedUp;
  final int remainingBackupCount;
  final VoidCallback onConnect;
  final Future<void> Function(bool enabled)? onAutoChanged;
  final Future<void> Function()? onBackupNow;
  final Future<void> Function()? onDisconnect;
  final Future<void> Function()? onRetryConnection;
  final Future<void> Function(String jobId)? onRetry;
  final UnbackedRetentionPolicy unbackedRetention;
  final BackedRetentionPolicy backedRetention;
  final ValueChanged<UnbackedRetentionPolicy> onUnbackedRetentionChanged;
  final ValueChanged<BackedRetentionPolicy> onBackedRetentionChanged;
  final bool showRetention;
  final LanBackupDiscoverySnapshot discovery;
  final Future<void> Function()? onSearchHosts;
  final Future<void> Function(LanBackupDiscoveredHost host)? onSelectHost;
  final Future<void> Function()? onRequestApproval;
  final VoidCallback? onCancelApproval;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final PackingProofSemanticColors semanticColors =
        Theme.of(context).extension<PackingProofSemanticColors>() ??
        PackingProofTheme.semanticColors;
    final LanBackupSummary summary = snapshot.summary;
    final LanBackupJob? active =
        summary.activeJob?.state == LanBackupJobState.uploading
        ? summary.activeJob
        : null;
    final LanBackupJob? failed =
        summary.problemJob?.state == LanBackupJobState.failed
        ? summary.problemJob
        : null;
    final LanBackupJob? paused =
        summary.problemJob?.state == LanBackupJobState.paused
        ? summary.problemJob
        : null;
    // 本机原片已被清理的未完成任务不会再上传，不能再说成「等待自动续传」。
    final bool problemJobLostLocalSource =
        (paused ?? failed)?.localDeletedAt != null;
    final LanBackupJob? classifiedFailure = failed;
    final LanBackupFailureKind? failureKind =
        active == null &&
            (snapshot.connectionStatus == LanConnectionStatus.notBackupHost ||
                summary.dominantFailureKind ==
                    LanBackupFailureKind.notBackupHost)
        ? LanBackupFailureKind.notBackupHost
        : active == null &&
              (snapshot.connectionStatus == LanConnectionStatus.rePair ||
                  summary.dominantFailureKind ==
                      LanBackupFailureKind.credentialInvalid)
        ? LanBackupFailureKind.credentialInvalid
        : classifiedFailure?.failureKind;
    final int pending = snapshot.pendingCount;
    final int progress = ((active?.progress ?? 0) * 100).round();
    final bool paired = snapshot.endpoint != null;
    final String remainingLabel = remainingBackupCount == 0
        ? 'Đã hoàn tất'
        : '$remainingBackupCount video chưa sao lưu';
    final bool online =
        active != null ||
        snapshot.connectionStatus == LanConnectionStatus.connected;
    final bool needsRepair =
        active == null &&
        (snapshot.connectionStatus == LanConnectionStatus.rePair ||
            snapshot.connectionStatus == LanConnectionStatus.notBackupHost ||
            failureKind == LanBackupFailureKind.credentialInvalid ||
            failureKind == LanBackupFailureKind.notBackupHost);
    final bool connecting =
        snapshot.connectionStatus == LanConnectionStatus.connecting;
    final bool awaitingApproval =
        snapshot.connectionStatus == LanConnectionStatus.awaitingApproval;
    final bool approvalFailed =
        snapshot.connectionStatus == LanConnectionStatus.approvalDenied ||
        snapshot.connectionStatus == LanConnectionStatus.approvalUnavailable;
    final bool approvalDenied =
        snapshot.connectionStatus == LanConnectionStatus.approvalDenied;
    final bool offline =
        snapshot.connectionStatus == LanConnectionStatus.offline;
    final bool hasQueuedWork = active != null || summary.pendingCount > 0;
    final bool hasNonBlockingStorageIssue =
        online &&
        hasQueuedWork &&
        paused?.failureKind == LanBackupFailureKind.storageUnavailable;
    final String stateLabel = discovery.searching && !paired
        ? 'Đang tìm'
        : awaitingApproval
        ? 'Chờ cấp quyền'
        : approvalFailed
        ? 'Chưa được phép'
        : connecting
        ? 'Đang kết nối'
        : online
        ? 'Trực tuyến'
        : needsRepair
        ? 'Cần cấp quyền'
        : offline
        ? 'Ngoại tuyến'
        : paired
        ? 'Ngoại tuyến'
        : 'Chưa kết nối';
    final Color stateForeground = online
        ? colors.primary
        : needsRepair || approvalFailed
        ? const Color(0xFFA35A16)
        : discovery.searching || awaitingApproval || connecting
        ? colors.primary
        : colors.onSurfaceVariant;
    final String? status = awaitingApproval || approvalFailed
        ? snapshot.message
        : offline
        ? (snapshot.message?.isNotEmpty == true
              ? snapshot.message!
              : paired
              ? 'Máy tính ngoại tuyến, đã tạm dừng sao lưu'
              : 'Máy tính ngoại tuyến. Kiểm tra Wi-Fi rồi tìm lại.')
        : !snapshot.connected
        ? 'Tự sao lưu sau khi quét QR máy tính'
        : failureKind == LanBackupFailureKind.notBackupHost
        ? 'Máy tính này không ở chế độ sao lưu video. Đổi chế độ hoặc tìm lại.'
        : needsRepair
        ? 'Kết nối hết hiệu lực. Hãy gửi yêu cầu lại và cho phép trên máy tính.'
        : connecting
        ? 'Đang kết nối lại máy tính'
        : active != null
        ? 'Đang sao lưu · $progress%'
        : problemJobLostLocalSource
        ? 'Video gốc trên máy đã bị xóa, không thể tải lên'
        : failed != null
        ? (failed.errorMessage ?? 'Sao lưu thất bại')
        : paused != null && !hasNonBlockingStorageIssue
        ? (paused.errorMessage ?? 'Chờ tự động tải tiếp')
        : pending > 0
        ? 'Còn $pending video chờ sao lưu'
        : remainingBackupCount > 0
        ? '$remainingBackupCount video chờ sao lưu'
        : allBackedUp && online
        ? 'Sao lưu hoàn tất'
        : null;

    final String disconnectedMessage = awaitingApproval || approvalFailed
        ? (snapshot.message ?? 'Hãy xử lý yêu cầu kết nối trên máy tính')
        : offline
        ? (snapshot.message?.isNotEmpty == true
              ? snapshot.message!
              : 'Máy tính ngoại tuyến. Kiểm tra Wi-Fi rồi tìm lại.')
        : discovery.searching
        ? (discovery.hosts.isEmpty
              ? discovery.message ?? 'Đang tìm máy sao lưu trong cùng mạng Wi-Fi'
              : 'Đang tìm lại, giữ danh sách máy đã tìm thấy trước đó')
        : discovery.hosts.where((host) => host.reachable).length > 1
        ? 'Tìm thấy ${discovery.hosts.where((host) => host.reachable).length} máy sao lưu, hãy chọn một máy'
        : discovery.hosts.where((host) => host.reachable).length == 1
        ? 'Đã tìm thấy máy sao lưu, chờ cho phép kết nối trên máy tính'
        : discovery.hosts.isNotEmpty
        ? 'Chưa tìm thấy máy trực tuyến, giữ kết quả tìm lần trước'
        : discovery.message ?? 'Tự tìm máy sao lưu, cần cho phép kết nối trên máy tính';

    return Container(
      key: const Key('computer-backup-settings'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Sao lưu vào PC',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (paired)
                      Text(
                        snapshot.endpoint!.computerName.isEmpty
                            ? snapshot.endpoint!.baseUri.host
                            : '${snapshot.endpoint!.computerName} · ${snapshot.endpoint!.baseUri.host}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      )
                    else
                      Row(
                        children: <Widget>[
                          Text(
                            remainingLabel,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            ' · Tự sao lưu sau kết nối',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                key: const Key('computer-backup-state-text'),
                stateLabel,
                style: TextStyle(
                  color: stateForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (paired && onDisconnect != null) ...<Widget>[
                const SizedBox(width: 8),
                IconButton(
                  key: const Key('delete-computer-button'),
                  tooltip: 'Xóa máy tính',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    foregroundColor: colors.error,
                    side: BorderSide(
                      color: colors.error.withValues(alpha: 0.55),
                    ),
                    shape: const CircleBorder(),
                    minimumSize: const Size.square(36),
                    maximumSize: const Size.square(36),
                  ),
                  onPressed: onDisconnect,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (!paired) ...<Widget>[
            Column(
              key: (awaitingApproval || approvalFailed)
                  ? const Key('backup-approval-status')
                  : const Key('backup-host-search-status'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  viDisplayMessage(disconnectedMessage),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.35,
                    fontWeight: awaitingApproval || approvalFailed
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (discovery.searching) ...<Widget>[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    key: const Key('backup-host-search-progress'),
                    value: discovery.progress,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ],
              ],
            ),
            if (discovery.hosts.isNotEmpty &&
                !awaitingApproval &&
                !approvalFailed) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Máy tính tìm thấy',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              ...discovery.hosts.map(
                (LanBackupDiscoveredHost host) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: ValueKey<String>(
                        'discovered-backup-host-${host.nodeId}',
                      ),
                      onTap:
                          onSelectHost == null ||
                              !host.compatible ||
                              !host.reachable ||
                              offline
                          ? null
                          : () => onSelectHost!(host),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    host.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    !host.reachable
                                        ? '${host.address} · Tìm thấy lần trước'
                                        : host.compatible
                                        ? host.address
                                        : '${host.address} · ${host.compatibilityMessage ?? 'Chưa tương thích'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              !host.reachable
                                  ? 'Không trực tuyến'
                                  : host.compatible && !offline
                                  ? 'Kết nối'
                                  : host.compatible && offline
                                  ? 'Ngoại tuyến'
                                  : 'Chưa tương thích',
                              style: TextStyle(
                                color:
                                    host.compatible &&
                                        host.reachable &&
                                        !offline
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (awaitingApproval)
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  key: const Key('cancel-backup-approval-button'),
                  onPressed: onCancelApproval,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Hủy chờ'),
                ),
              )
            else
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: const Key('search-backup-host-button'),
                      onPressed: discovery.searching
                          ? null
                          : approvalDenied && onRequestApproval != null
                          ? onRequestApproval
                          : onSearchHosts,
                      icon: Icon(
                        approvalDenied
                            ? Icons.refresh_rounded
                            : Icons.wifi_find_rounded,
                        size: 18,
                      ),
                      label: Text(
                        discovery.searching
                            ? 'Đang tìm'
                            : approvalDenied
                            ? 'Gửi yêu cầu lại'
                            : 'Tìm lại',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: const Key('connect-computer-button'),
                      onPressed: discovery.searching ? null : onConnect,
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      label: const Text('Quét mã kết nối'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ],
              ),
          ],
          if (snapshot.endpoint != null) ...<Widget>[
            SizedBox(
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Text(
                    key: const Key('connected-computer-summary'),
                    viDisplayMessage(status ?? remainingLabel),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (active != null && !needsRepair)
                    Positioned(
                      key: const Key('backup-progress-slot'),
                      left: 0,
                      right: 0,
                      bottom: -6,
                      child: LinearProgressIndicator(value: active.progress),
                    ),
                ],
              ),
            ),
            if (hasNonBlockingStorageIssue) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                key: const Key('backup-nonblocking-storage-warning'),
                'Một số video chưa đọc được, các video khác vẫn tiếp tục sao lưu',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ],
          if (showRetention) ...<Widget>[
            const SizedBox(height: 14),
            _RetentionDropdowns(
              unbackedRetention: unbackedRetention,
              backedRetention: backedRetention,
              onUnbackedRetentionChanged: onUnbackedRetentionChanged,
              onBackedRetentionChanged: onBackedRetentionChanged,
            ),
          ],
          if (paired && awaitingApproval) ...<Widget>[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('cancel-backup-approval-button'),
                onPressed: onCancelApproval,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Hủy chờ'),
              ),
            ),
          ] else if (paired && approvalFailed) ...<Widget>[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                key: const Key('retry-backup-approval-button'),
                onPressed: onRequestApproval,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Gửi yêu cầu lại'),
              ),
            ),
          ] else if (paired && failureKind != null) ...<Widget>[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('backup-failure-action-button'),
                onPressed: switch (failureKind.recoveryAction) {
                  LanBackupRecoveryAction.rescan => onRequestApproval,
                  LanBackupRecoveryAction.retryConnection => onRetryConnection,
                  LanBackupRecoveryAction.updateComputer => null,
                  LanBackupRecoveryAction.retryBackup =>
                    online && onRetry != null
                        ? () => onRetry!(classifiedFailure!.id)
                        : null,
                },
                icon: Icon(
                  failureKind == LanBackupFailureKind.credentialInvalid ||
                          failureKind == LanBackupFailureKind.notBackupHost
                      ? Icons.admin_panel_settings_rounded
                      : failureKind == LanBackupFailureKind.incompatibleVersion
                      ? Icons.system_update_rounded
                      : failureKind == LanBackupFailureKind.offlineOrTimeout
                      ? Icons.wifi_find_rounded
                      : Icons.refresh_rounded,
                ),
                label: Text(failureKind.recoveryLabel),
              ),
            ),
          ] else if (paired) ...<Widget>[
            if (failed != null) ...<Widget>[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  key: const Key('backup-now-button'),
                  onPressed: online && onRetry != null
                      ? () => onRetry!(failed.id)
                      : null,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Thử sao lưu lại'),
                ),
              ),
            ] else if (!online || connecting) ...<Widget>[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  key: const Key('backup-now-button'),
                  onPressed: connecting ? null : onRetryConnection,
                  icon: Icon(
                    connecting ? Icons.sync_rounded : Icons.refresh_rounded,
                  ),
                  label: Text(connecting ? 'Đang kết nối' : 'Kết nối lại'),
                ),
              ),
            ] else ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.tonal(
                      key: const Key('backup-now-button'),
                      onPressed: !allBackedUp ? onBackupNow : null,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Sao lưu ngay'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      key: const Key('auto-backup-button'),
                      onPressed: onAutoChanged == null
                          ? null
                          : () => onAutoChanged!(!snapshot.autoEnabled),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: snapshot.autoEnabled
                            ? null
                            : semanticColors.dangerAction,
                        foregroundColor: snapshot.autoEnabled
                            ? null
                            : semanticColors.onDangerAction,
                      ),
                      child: Text(snapshot.autoEnabled ? 'Tạm dừng tải lên' : 'Tiếp tục tải lên'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
