import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

class AudioRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  String? _currentPath;

  Future<bool> hasPermission() async {
    return await _recorder.hasPermission();
  }

  Future<void> startRecording() async {
    try {
      if (await hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        _currentPath = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _recorder.start(const RecordConfig(), path: _currentPath!);
        debugPrint('Started recording to $_currentPath');
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      debugPrint('Stopped recording, saved to $path');
      return path;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      return null;
    }
  }

  Future<void> playAudio(String path) async {
    try {
      // SourceUrl is for web/network, SourceDeviceFile is for local
      if (kIsWeb) {
         await _player.play(UrlSource(path));
      } else {
         await _player.play(DeviceFileSource(path));
      }
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }
  }

  Future<void> stopPlayback() async {
    await _player.stop();
  }
  
  Future<bool> isRecording() async => await _recorder.isRecording();
}
