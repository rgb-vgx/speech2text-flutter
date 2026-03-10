import 'package:flutter/material.dart';
import '../services/speech_service.dart';
import '../widgets/transcript_view.dart';
import '../models/speech_result.dart';

class SpeechScreen extends StatefulWidget {
  const SpeechScreen({super.key});

  @override
  State<SpeechScreen> createState() => _SpeechScreenState();
}

class _SpeechScreenState extends State<SpeechScreen> {
  final SpeechService _speechService = SpeechService();
  final List<SpeechResult> _transcripts = [];
  
  bool _isRecording = false;
  bool _isReady = false;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _initService();
  }
  
  Future<void> _initService() async {
    setState(() => _isLoading = true);
    
    try {
      await _speechService.initialize();
      setState(() => _isReady = true);
      
      // Listen to streams
      _speechService.transcriptStream.listen((text) {
        setState(() {
          _transcripts.add(SpeechResult(text: text));
        });
      });
      
      _speechService.recordingStateStream.listen((isRecording) {
        setState(() => _isRecording = isRecording);
      });
      
      _speechService.errorStream.listen((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      });
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Init error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  Future<void> _toggleRecording() async {
    try {
      await _speechService.toggleRecording();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
  
  void _clearTranscripts() {
    setState(() {
      _transcripts.clear();
    });
  }
  
  @override
  void dispose() {
    _speechService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech to Text'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Ready status indicator
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Chip(
              label: Text(
                _isReady ? 'Sẵn sàng' : 'Đang tải...',
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: _isReady ? Colors.green.shade100 : Colors.grey.shade200,
              avatar: Icon(
                _isReady ? Icons.check_circle : Icons.hourglass_empty,
                size: 18,
                color: _isReady ? Colors.green : Colors.grey,
              ),
            ),
          ),
          // Clear button
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearTranscripts,
            tooltip: 'Xóa lịch sử',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Status bar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: _isRecording 
                      ? Colors.red.shade100 
                      : Colors.grey.shade100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isRecording) ...[
                        const Icon(Icons.mic, color: Colors.red),
                        const SizedBox(width: 8),
                        const Text(
                          'Đang ghi âm...',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else ...[
                        const Icon(Icons.mic_off, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Text(
                          'Nhấn nút để bắt đầu',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Transcript view
                Expanded(
                  child: TranscriptView(transcripts: _transcripts),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: _toggleRecording,
        backgroundColor: _isRecording ? Colors.red : Colors.blue,
        child: Icon(
          _isRecording ? Icons.stop : Icons.mic,
          size: 36,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
