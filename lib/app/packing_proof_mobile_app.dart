import 'dart:async';

import 'package:flutter/material.dart';

import 'vi_text.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../models/app_settings.dart';
import '../platform/platform_container.dart';
import '../screens/packing_home_screen.dart';
import '../services/session_repository.dart';
import 'app_build_config.dart';
import 'packing_proof_theme.dart';

class PackingProofMobileApp extends StatefulWidget {
  const PackingProofMobileApp({
    this.buildConfig = AppBuildConfig.environment,
    this.repository,
    this.settingsLoader,
    super.key,
  });

  final AppBuildConfig buildConfig;
  final SessionRepository? repository;
  final Future<AppSettings> Function()? settingsLoader;

  static const Color forest = PackingProofTheme.forest;
  static const Color ink = PackingProofTheme.ink;
  static const Color mineral = Color(0xFFF4F5F2);
  static const ThemeMode themeMode = ThemeMode.system;

  @override
  State<PackingProofMobileApp> createState() => _PackingProofMobileAppState();
}

class _PackingProofMobileAppState extends State<PackingProofMobileApp> {
  late final SessionRepository _repository;
  late Future<AppSettings> _settings;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        SessionRepository(
          availableRecordingStorageBytes: AppContainer.forCurrentPlatform()
              .backup
              .availableRecordingStorageBytes,
        );
    _settings = _loadSettings();
  }

  Future<AppSettings> _loadSettings() =>
      (widget.settingsLoader?.call() ?? _repository.loadSettings()).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw TimeoutException('Khởi tạo ứng dụng quá 15 giây'),
      );

  void _retryLoadSettings() {
    setState(() {
      _settings = _loadSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: widget.buildConfig.appTitle,
      debugShowCheckedModeBanner: false,
      locale: const Locale('vi', 'VN'),
      supportedLocales: const <Locale>[Locale('vi', 'VN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: PackingProofTheme.light(),
      darkTheme: PackingProofTheme.dark(),
      themeMode: PackingProofMobileApp.themeMode,
      home: FutureBuilder<AppSettings>(
        future: _settings,
        builder: (BuildContext context, AsyncSnapshot<AppSettings> snapshot) {
          if (snapshot.hasError) {
            return _StartupLoadError(
              error: snapshot.error!,
              onRetry: _retryLoadSettings,
            );
          }
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return _StartupNoticeGate(
            buildConfig: widget.buildConfig,
            repository: _repository,
            settings: snapshot.data!,
          );
        },
      ),
    );
  }
}

class _StartupLoadError extends StatelessWidget {
  const _StartupLoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Không thể khởi động ứng dụng',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  viDisplayMessage('$error'),
                  key: const Key('startup-load-error'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartupNoticeGate extends StatefulWidget {
  const _StartupNoticeGate({
    required this.buildConfig,
    required this.repository,
    required this.settings,
  });

  final AppBuildConfig buildConfig;
  final SessionRepository repository;
  final AppSettings settings;

  @override
  State<_StartupNoticeGate> createState() => _StartupNoticeGateState();
}

class _StartupNoticeGateState extends State<_StartupNoticeGate> {
  static const int _noticeVersion = 1;
  bool _continueToCamera = false;

  @override
  Widget build(BuildContext context) {
    final bool needsNotice =
        widget.settings.startupNoticeVersion < _noticeVersion &&
        !_continueToCamera;
    if (!needsNotice) {
      return PackingHomeScreen(
        repository: widget.repository,
        buildConfig: widget.buildConfig,
      );
    }
    return StartupNoticeScreen(
      buildConfig: widget.buildConfig,
      onConfirm: () async {
        await widget.repository.saveStartupNoticeVersion(_noticeVersion);
        if (mounted) setState(() => _continueToCamera = true);
      },
    );
  }
}

class StartupNoticeScreen extends StatelessWidget {
  const StartupNoticeScreen({
    required this.buildConfig,
    required this.onConfirm,
    this.confirmLabel = 'Bắt đầu sử dụng',
    super.key,
  });

  final AppBuildConfig buildConfig;
  final Future<void> Function() onConfirm;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 系统字体放大时正文会高于屏幕，说明内容改为可滚动，
              // 确认按钮固定在底部，保证任何字体缩放下都能点到。
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    key: const Key('startup-notice-scroll'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: Image.asset(
                            'assets/images/app-icon.png',
                            key: const Key('startup-notice-app-icon'),
                            width: 72,
                            height: 72,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Chào mừng bạn',
                          key: Key('startup-notice-title'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          key: const Key('startup-notice-card'),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainer,
                            border: Border.all(color: colors.outlineVariant),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                'Bản Việt hóa không chính thức, dựa trên PackingProof Mobile\n'
                                'Công cụ quay video đóng hàng miễn phí, mã nguồn mở.\n\n'
                                'Video và mã vận đơn chỉ lưu trên thiết bị, không tải lên Internet.\n\n'
                                'Video chỉ được sao lưu qua mạng nội bộ khi bạn chủ động kết nối máy tính.',
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.65,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('startup-notice-confirm'),
                onPressed: onConfirm,
                child: Text(confirmLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
