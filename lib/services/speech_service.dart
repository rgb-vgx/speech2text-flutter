import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service for managing native speech recognition
class SpeechService {
  final SpeechToText _speech = SpeechToText();
  
  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLocale = 'vi-VN'; // Vietnamese
  
  final StreamController<String> _transcriptController = 
      StreamController<String>.broadcast();
  final StreamController<bool> _listeningStateController = 
      StreamController<bool>.broadcast();
  final StreamController<String> _errorController = 
      StreamController<String>.broadcast();
  final StreamController<double> _soundLevelController = 
      StreamController<double>.broadcast();
  
  /// Stream of transcribed text (final results)
  Stream<String> get transcriptStream => _transcriptController.stream;
  
  /// Stream of listening state
  Stream<bool> get recordingStateStream => _listeningStateController.stream;
  
  /// Stream of errors
  Stream<String> get errorStream => _errorController.stream;
  
  /// Stream of sound levels (for visualization)
  Stream<double> get soundLevelStream => _soundLevelController.stream;
  
  /// Check if listening
  bool get isRecording => _isListening;
  
  /// Check if available (always true for native)
  bool get isConnected => _isInitialized;
  
  /// Stream of connection state (for compatibility)
  Stream<bool> get connectionStateStream => 
      Stream.value(_isInitialized).asBroadcastStream();
  
  /// Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Request microphone permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      throw Exception('Microphone permission denied');
    }
    
    // Initialize speech recognition
    _isInitialized = await _speech.initialize(
      onError: (error) {
        _errorController.add(error.errorMsg);
        _isListening = false;
        _listeningStateController.add(false);
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          _listeningStateController.add(false);
        }
      },
    );
    
    if (!_isInitialized) {
      throw Exception('Speech recognition not available on this device');
    }
    
    // Check if Vietnamese is available
    final locales = await _speech.locales();
    final hasVietnamese = locales.any((locale) => 
        locale.localeId.startsWith('vi'));
    
    if (hasVietnamese) {
      _currentLocale = 'vi-VN';
    }
  }
  
  /// Start listening
  Future<void> startRecording() async {
    if (_isListening) return;
    
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      _isListening = true;
      _listeningStateController.add(true);
      
      await _speech.listen(
        onResult: _onResult,
        onSoundLevelChange: (level) {
          _soundLevelController.add(level);
        },
        localeId: _currentLocale,
        listenMode: ListenMode.dictation,
        cancelOnError: false,
        partialResults: true,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      );
    } catch (e) {
      _isListening = false;
      _listeningStateController.add(false);
      _errorController.add('Error starting speech recognition: $e');
      rethrow;
    }
  }
  
  void _onResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      // Final result - send to stream
      if (result.recognizedWords.isNotEmpty) {
        _transcriptController.add(result.recognizedWords);
      }
      
      // Auto-restart listening for continuous recognition
      if (_isListening) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_isListening) {
            _speech.listen(
              onResult: _onResult,
              onSoundLevelChange: (level) {
                _soundLevelController.add(level);
              },
              localeId: _currentLocale,
              listenMode: ListenMode.dictation,
              cancelOnError: false,
              partialResults: true,
              listenFor: const Duration(seconds: 30),
              pauseFor: const Duration(seconds: 3),
            );
          }
        });
      }
    }
  }
  
  /// Stop listening
  Future<void> stopRecording() async {
    if (!_isListening) return;
    
    _isListening = false;
    await _speech.stop();
    _listeningStateController.add(false);
  }
  
  /// Toggle listening
  Future<void> toggleRecording() async {
    if (_isListening) {
      await stopRecording();
    } else {
      await startRecording();
    }
  }
  
  /// Set locale (language)
  void setLocale(String localeId) {
    _currentLocale = localeId;
  }
  
  /// Get available locales
  Future<List<LocaleName>> getLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    return await _speech.locales();
  }
  
  /// Dispose resources
  Future<void> dispose() async {
    await stopRecording();
    await _transcriptController.close();
    await _listeningStateController.close();
    await _errorController.close();
    await _soundLevelController.close();
  }
}
