import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // لاستخدام kIsWeb و defaultTargetPlatform
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import '../core/di/injection_container.dart';
import '../data/datasources/quizzes_remote_data_source.dart';

class AudioRecorderWidget extends StatefulWidget {
  final String? initialUrl;
  final Function(String) onUploadComplete;

  const AudioRecorderWidget({
    super.key,
    this.initialUrl,
    required this.onUploadComplete,
  });

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  late AudioRecorder _recorder;
  late AudioPlayer _player;
  String? _recordedFilePath;
  bool _isRecording = false;
  bool _isPlaying = false;
  bool _isUploading = false;
  String? _currentUrl;

  Timer? _timer;
  int _recordDuration = 0;

  @override
  void initState() {
    super.initState();
    _recorder = AudioRecorder();
    _player = AudioPlayer();
    _currentUrl = widget.initialUrl;

    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _startRecording() async {
    try {
      debugPrint('--- STARTING RECORDING PROCESS ---');

      // استخدام defaultTargetPlatform بدلاً من Platform للوقاية من انهيار الويب
      final bool isWeb = kIsWeb;
      final bool isWindows =
          !isWeb && defaultTargetPlatform == TargetPlatform.windows;
      final bool isMobile =
          !isWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);

      // 1. التحقق من الأذونات بطريقة آمنة
      debugPrint('Checking microphone permission...');
      if (isWeb) {
        if (!await _recorder.hasPermission()) {
          throw Exception('يرجى السماح للمتصفح بالوصول للميكروفون');
        }
      } else {
        // في الموبايل نحتاج طلب الإذن، في ويندوز نكتفي بفحص المكتبة
        if (isMobile) {
          var status = await Permission.microphone.request();
          if (status != PermissionStatus.granted) {
            throw Exception('يجب منح إذن الميكروفون من إعدادات النظام');
          }
        } else {
          if (!await _recorder.hasPermission()) {
            throw Exception('الميكروفون غير متاح أو لم يتم منح الإذن');
          }
        }
      }

      // 2. تجهيز المسار (بدون استخدام plugins إذا فشلت)
      String? path;
      debugPrint('Preparing storage path...');
      if (isWeb) {
        path = ''; // الويب لا يحتاج مساراً في البداية
      } else {
        try {
          // محاولة الحصول على مسار آمن
          final dir = await getTemporaryDirectory();
          path = p.join(
            dir.path,
            'rec_${DateTime.now().millisecondsSinceEpoch}.${isWindows ? 'wav' : 'm4a'}',
          );
        } catch (e) {
          debugPrint('Path provider failed, using hardcoded fallback...');
          // خطة بديلة قوية لويندوز لا تعتمد على أي Plugins (تخطي الويب هنا)
          if (isWindows) {
            final envTemp = Platform.environment['TEMP'];
            final tempDir = envTemp ?? 'C:\\Temp';
            path = p.join(
              tempDir,
              'rec_${DateTime.now().millisecondsSinceEpoch}.wav',
            );
            Directory(tempDir).createSync(recursive: true);
          } else {
            rethrow;
          }
        }
      }

      // 3. إعدادات التسجيل - استخدام pcm16bits (بالـ s) لضمان التوافق مع النسخة 5.x من مكتبة record
      final config = (isWeb || isWindows)
          ? const RecordConfig(
              encoder: AudioEncoder.pcm16bits,
              sampleRate: 44100,
              numChannels: 1,
            )
          : const RecordConfig(
              encoder: AudioEncoder.aacLc,
              bitRate: 128000,
              sampleRate: 44100,
              numChannels: 1,
            );

      // 4. البدء الفعلي
      if (await _recorder.isRecording()) await _recorder.stop();

      await _recorder.start(config, path: path ?? '');

      debugPrint('Recording STARTED successfully!');

      _recordDuration = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) setState(() => _recordDuration++);
      });

      setState(() {
        _isRecording = true;
        _recordedFilePath = isWeb ? null : path;
      });
    } catch (e) {
      debugPrint('CRITICAL RECORDING ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التسجيل: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'تفاصيل',
              textColor: Colors.white,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('تفاصيل الخطأ التقني'),
                    content: SingleChildScrollView(
                      child: SelectableText(e.toString()),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('حسناً'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      _timer?.cancel();
      final path = await _recorder.stop();
      debugPrint('Stopped recording, file at: $path');

      setState(() {
        _isRecording = false;
        _recordedFilePath = path;
      });

      if (path != null) {
        if (kIsWeb) {
          // في الويب المسار هو عبارة عن Blob URL ولا نحتاج للتأكد من وجوده كملف
          await _uploadAudio(path);
        } else if (File(path).existsSync()) {
          await _uploadAudio(path);
        } else {
          debugPrint('Recording file not found at $path');
        }
      }
    } catch (e) {
      debugPrint('Error stopping record: $e');
      setState(() => _isRecording = false);
    }
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        setState(() {
          _recordedFilePath = path;
        });
        await _uploadAudio(path);
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('فشل اختيار الملف: $e')));
      }
    }
  }

  Future<void> _play() async {
    try {
      if (_recordedFilePath != null) {
        if (kIsWeb) {
          // في الويب المسار هو Blob URL
          await _player.play(UrlSource(_recordedFilePath!));
        } else if (File(_recordedFilePath!).existsSync()) {
          await _player.play(DeviceFileSource(_recordedFilePath!));
        }
      } else if (_currentUrl != null && _currentUrl!.isNotEmpty) {
        // Handle relative URLs from backend
        final fullUrl = _currentUrl!.startsWith('http')
            ? _currentUrl!
            : '${sl<QuizzesRemoteDataSource>().dio.options.baseUrl.replaceAll('/api/', '')}${_currentUrl!}';
        await _player.play(UrlSource(fullUrl));
      }
    } catch (e) {
      debugPrint('Error playing: $e');
    }
  }

  Future<void> _stopPlayer() async {
    await _player.stop();
  }

  Future<void> _uploadAudio(String path) async {
    setState(() => _isUploading = true);
    try {
      debugPrint('Uploading file: $path');
      final url = await sl<QuizzesRemoteDataSource>().uploadAudio(path);
      debugPrint('Upload success, URL: $url');
      setState(() {
        _currentUrl = url;
        _isUploading = false;
      });
      widget.onUploadComplete(url);
    } catch (e) {
      debugPrint('Upload failed: $e');
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('فشل رفع الملف للسيرفر: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasLocalFile = false;
    if (_recordedFilePath != null) {
      if (kIsWeb) {
        hasLocalFile = true;
      } else {
        try {
          hasLocalFile = File(_recordedFilePath!).existsSync();
        } catch (_) {}
      }
    }

    final hasAudio =
        hasLocalFile || (_currentUrl != null && _currentUrl!.isNotEmpty);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isRecording)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              _formatDuration(_recordDuration),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        if (_isUploading)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else ...[
          IconButton(
            icon: Icon(_isRecording ? Icons.stop : Icons.mic),
            color: _isRecording ? Colors.red : Theme.of(context).primaryColor,
            onPressed: _isRecording ? _stopRecording : _startRecording,
            tooltip: _isRecording ? 'إيقاف التسجيل' : 'بدء التسجيل',
          ),
          if (!_isRecording)
            IconButton(
              icon: const Icon(Icons.upload_file),
              color: Theme.of(context).primaryColor,
              onPressed: _pickAudioFile,
              tooltip: 'اختيار ملف من الجهاز',
            ),
          if (hasAudio && !_isRecording)
            IconButton(
              icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
              onPressed: _isPlaying ? _stopPlayer : _play,
              tooltip: _isPlaying ? 'إيقاف' : 'تشغيل المعاينة',
            ),
        ],
        if (_currentUrl != null &&
            _currentUrl!.isNotEmpty &&
            !_isRecording &&
            !_isUploading)
          const Icon(Icons.check_circle, color: Colors.green, size: 16),
      ],
    );
  }
}
