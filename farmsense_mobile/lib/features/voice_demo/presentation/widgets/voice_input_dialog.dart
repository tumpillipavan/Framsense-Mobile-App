import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../theme/app_theme.dart';

class VoiceInputDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<String>? examples;

  const VoiceInputDialog({
    super.key,
    this.title = 'Voice Input for Livestock',
    this.subtitle = 'Speak the livestock details naturally. Example: "Tag COW-001, cow, Holstein breed, female, healthy, weight 500 kg, born 2023"',
    this.examples,
  });

  @override
  State<VoiceInputDialog> createState() => _VoiceInputDialogState();
}

class _VoiceInputDialogState extends State<VoiceInputDialog> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _recognizedText = '';
  bool _speechEnabled = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) => debugPrint('onStatus: $status'),
        onError: (errorNotification) => debugPrint('onError: $errorNotification'),
      );
      if (mounted) {
        setState(() {
          _speechEnabled = available;
        });
      }
    } catch (e) {
      debugPrint('Speech initialization error: $e');
    }
  }

  void _toggleListening() async {
    if (!_isListening && _speechEnabled) {
      setState(() {
        _isListening = true;
        _recognizedText = ''; // Clear previous text on new session, or keep? usually clear.
      });
      _speech.listen(
        onResult: (val) {
          setState(() {
            _recognizedText = val.recognizedWords;
          });
        },
      );
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Subtitle
              Text(
                widget.subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: FarmColors.grey,
                ),
              ),
              const SizedBox(height: 24),

              // Examples
              if (widget.examples != null && widget.examples!.isNotEmpty) ...[
                Text(
                  'Example phrases:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...widget.examples!.map((example) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '"$example"',
                    style: TextStyle(color: Colors.grey[800], fontStyle: FontStyle.italic),
                  ),
                )),
                const SizedBox(height: 24),
              ],
  
              // Recording Area/Button
              Center(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      if (_recognizedText.isNotEmpty) ...[
                        Text(
                          _recognizedText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: FarmColors.dark,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
  
                      ElevatedButton.icon(
                        onPressed: _speechEnabled ? _toggleListening : null,
                        icon: Icon(_isListening ? Icons.stop : Icons.mic),
                        label: Text(_isListening ? 'Stop Recording' : 'Start Recording'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isListening ? FarmColors.error : Colors.white,
                          foregroundColor: _isListening ? Colors.white : FarmColors.primaryGreen,
                          elevation: 0,
                          side: BorderSide(
                            color: _isListening ? Colors.transparent : FarmColors.primaryGreen,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                      if (!_speechEnabled)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Microphone not available',
                            style: TextStyle(color: FarmColors.error, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
  
              // Actions - moved outside scroll view if we wanted sticky, but user has overflow issue so scrolling everything is safer for now.
              // Actually, keeping actions inside scroll view is fine, just ensures they are reachable.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: FarmColors.grey), overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _recognizedText.isNotEmpty 
                          ? () => Navigator.of(context).pop(_recognizedText) 
                          : null,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Apply', overflow: TextOverflow.ellipsis),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FarmColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


