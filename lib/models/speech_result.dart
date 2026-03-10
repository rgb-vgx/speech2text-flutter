/// Model for speech recognition result
class SpeechResult {
  final String text;
  final DateTime timestamp;
  
  SpeechResult({
    required this.text,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
  
  @override
  String toString() => text;
}
