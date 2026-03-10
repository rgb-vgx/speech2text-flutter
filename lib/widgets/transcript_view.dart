import 'package:flutter/material.dart';
import '../models/speech_result.dart';

/// Widget to display transcribed text
class TranscriptView extends StatelessWidget {
  final List<SpeechResult> transcripts;
  
  const TranscriptView({
    super.key,
    required this.transcripts,
  });

  @override
  Widget build(BuildContext context) {
    if (transcripts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.record_voice_over,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Chưa có nội dung',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Nhấn nút micro để bắt đầu ghi âm',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: transcripts.length,
      itemBuilder: (context, index) {
        final transcript = transcripts[index];
        return _TranscriptItem(
          transcript: transcript,
          index: index + 1,
        );
      },
    );
  }
}

class _TranscriptItem extends StatelessWidget {
  final SpeechResult transcript;
  final int index;
  
  const _TranscriptItem({
    required this.transcript,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatTime(transcript.timestamp);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.blue,
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeStr,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              transcript.text,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
           '${time.minute.toString().padLeft(2, '0')}:'
           '${time.second.toString().padLeft(2, '0')}';
  }
}
