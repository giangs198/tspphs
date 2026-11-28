import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:packing_proof_mobile/models/speech_prompt.dart';

const int _assetVersion = 4;
const String _audioFormat = 'audio-24khz-48kbitrate-mono-mp3';
const int _minimumAudioBytes = 128;

Future<void> main() async {
  final Directory output = Directory(SpeechPrompt.assetDirectory);
  await output.create(recursive: true);
  final File manifestFile = File('${output.path}/manifest.json');
  final Map<String, Object?> existingManifest = await _readManifest(
    manifestFile,
  );
  final Map<String, Map<String, Object?>> existingEntries =
      <String, Map<String, Object?>>{};
  final Object? prompts = existingManifest['prompts'];
  if (prompts is List<Object?>) {
    for (final Object? value in prompts) {
      if (value is Map<String, Object?> && value['id'] is String) {
        existingEntries[value['id']! as String] = value;
      }
    }
  }

  final List<Map<String, Object>> manifestEntries = <Map<String, Object>>[];
  final Set<String> expectedFiles = <String>{};
  int reused = 0;
  int generated = 0;

  for (final SpeechPrompt prompt in SpeechPrompt.values) {
    expectedFiles.add(prompt.assetName);
    final File destination = File('${output.path}/${prompt.assetName}');
    final String cacheKey = _cacheKey(prompt.text, prompt.voice);
    final Map<String, Object?>? existing = existingEntries[prompt.name];
    if (await _isReusable(
      prompt: prompt,
      destination: destination,
      existing: existing,
      cacheKey: cacheKey,
    )) {
      reused++;
      stdout.writeln('复用 ${prompt.assetName}');
    } else {
      await _generate(prompt, destination);
      generated++;
      stdout.writeln('生成 ${prompt.assetName}（${prompt.voice}）');
    }

    final int bytes = await destination.length();
    final String fileHash = await _fileSha256(destination);
    manifestEntries.add(<String, Object>{
      'id': prompt.name,
      'text': prompt.text,
      'priority': prompt.priority.name,
      'voice': prompt.voice,
      'file': prompt.assetName,
      'bytes': bytes,
      'sha256': fileHash,
      'cacheKey': cacheKey,
    });
  }

  await for (final FileSystemEntity entity in output.list()) {
    if (entity is File &&
        entity.path.toLowerCase().endsWith('.mp3') &&
        !expectedFiles.contains(_fileName(entity.path))) {
      await entity.delete();
      stdout.writeln('移除过期语音 ${_fileName(entity.path)}');
    }
  }

  final String manifestText =
      '${const JsonEncoder.withIndent('  ').convert(<String, Object>{'version': _assetVersion, 'format': _audioFormat, 'generator': 'eSpeak (offline) + FFmpeg', 'prompts': manifestEntries})}\n';
  if (!await manifestFile.exists() ||
      await manifestFile.readAsString() != manifestText) {
    await manifestFile.writeAsString(manifestText, flush: true);
  }
  stdout.writeln('固定语音：复用 $reused，生成 $generated');
}

Future<Map<String, Object?>> _readManifest(File file) async {
  if (!await file.exists()) return <String, Object?>{};
  try {
    final Object? value = jsonDecode(await file.readAsString());
    return value is Map<String, Object?> ? value : <String, Object?>{};
  } on Object {
    return <String, Object?>{};
  }
}

Future<bool> _isReusable({
  required SpeechPrompt prompt,
  required File destination,
  required Map<String, Object?>? existing,
  required String cacheKey,
}) async {
  if (existing == null || !await destination.exists()) return false;
  final int bytes = await destination.length();
  if (bytes < _minimumAudioBytes ||
      existing['text'] != prompt.text ||
      existing['priority'] != prompt.priority.name ||
      existing['voice'] != prompt.voice ||
      existing['file'] != prompt.assetName ||
      existing['bytes'] != bytes ||
      existing['cacheKey'] != cacheKey) {
    return false;
  }
  return existing['sha256'] == await _fileSha256(destination);
}

Future<void> _generate(SpeechPrompt prompt, File destination) async {
  final Directory temp = await Directory.systemTemp.createTemp('donghangviet-tts-');
  final String wav = '${temp.path}/prompt.wav';
  final String mp3 = '${temp.path}/prompt.mp3';
  final String espeak = Platform.environment['ESPEAK_EXE'] ?? 'espeak';
  final String ffmpeg = Platform.environment['FFMPEG_EXE'] ?? 'ffmpeg';
  try {
    final ProcessResult speech = await Process.run(espeak, <String>[
      '-b', '1', '-v', prompt.voice, '-s', '150', '-w', wav, prompt.text,
    ]);
    if (speech.exitCode != 0) {
      throw StateError('eSpeak: ${speech.stderr}');
    }
    final ProcessResult encode = await Process.run(ffmpeg, <String>[
      '-hide_banner', '-loglevel', 'error', '-y', '-i', wav,
      '-ar', '24000', '-ac', '1', '-b:a', '48k', mp3,
    ]);
    if (encode.exitCode != 0) {
      throw StateError('FFmpeg: ${encode.stderr}');
    }
    final File generated = File(mp3);
    if (await generated.length() < _minimumAudioBytes) {
      throw StateError('Invalid speech file');
    }
    await generated.copy(destination.path);
  } finally {
    await temp.delete(recursive: true);
  }
}

String _cacheKey(String text, String voice) {
  final String input = '$text|$voice|$_audioFormat|$_assetVersion';
  return sha256.convert(utf8.encode(input)).toString();
}

Future<String> _fileSha256(File file) async =>
    sha256.convert(await file.readAsBytes()).toString();

String _fileName(String path) => path.replaceAll('\\', '/').split('/').last;
