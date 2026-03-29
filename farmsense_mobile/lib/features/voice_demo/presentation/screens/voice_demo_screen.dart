import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../widgets/voice_input_dialog.dart';

class VoiceDemoScreen extends ConsumerStatefulWidget {
  const VoiceDemoScreen({super.key});

  @override
  ConsumerState<VoiceDemoScreen> createState() => _VoiceDemoScreenState();
}

class _VoiceDemoScreenState extends ConsumerState<VoiceDemoScreen> with SingleTickerProviderStateMixin {
  String _currentText = '';
  Map<String, String> _extractedData = {};
  
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> _examplePhrases = [
    "I have a cow with tag COW-001, it's a Holstein breed, female, healthy, weighs 500 kg, born in 2023",
    "This is goat number GOAT-123, it's a Boer goat, male, currently sick, weighs 45 kg, born 2022",
    "Sheep with ID SHEEP-456, Merino breed, female, healthy condition, 60 kg weight, born 2023",
    "Chicken tagged CHICKEN-789, Rhode Island Red breed, female, healthy, weighs 2 kg, born 2024",
    "I'm adding a new cow, tag COW-002, Jersey breed, female, healthy, 450 kg, born January 2023",
    "Goat with tag GOAT-456, Nubian breed, male, recovering from illness, 50 kg, born 2022",
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Speech logic moved to dialog. _initSpeech and _listen removed from here.

  void _showVoiceInputModal() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(),
    );

    if (result != null && result.isNotEmpty) {
      await _processTranscript(result);
    }
  }

  Future<void> _processTranscript(String transcript) async {
    setState(() {
      _currentText = transcript;
      _extractedData = {}; // Clear to show loading or just reset
    });

    try {
      // Show processing snackbar or loading state if needed
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Processing with AI...'),
          duration: Duration(seconds: 1),
        ),
      );

      final resultData = await ref.read(insightRepositoryProvider).parseVoice(
        transcript: transcript,
      );

      setState(() {
        _extractedData = resultData.map((key, value) => MapEntry(key, value.toString()));
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Voice data processed successfully!'),
            backgroundColor: FarmColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI parsing failed: $e'),
            backgroundColor: FarmColors.error,
          ),
        );
      }
    }
  }

  void _processExampleClick(String phrase) {
    _processTranscript(phrase);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Input Demo'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header removed
            
            // Main Grid (Voice Input + Examples)
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                     return Row(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Expanded(child: _buildInputSection()),
                         const SizedBox(width: 16),
                         Expanded(child: _buildExamplesSection()),
                       ],
                     );
                }
                return Column(
                  children: [
                    _buildInputSection(),
                    const SizedBox(height: 16),
                    _buildExamplesSection(),
                  ],
                );
              }
            ),
            
            const SizedBox(height: 24),

            // Results Display
            if (_extractedData.isNotEmpty) ...[
                FadeTransition(
                  opacity: const AlwaysStoppedAnimation(1), // Could animate properly if needed
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎯 Extracted Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      FarmCard(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _extractedData.entries.map((entry) {
                             return _DataChip(label: entry.key, value: entry.value);
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Show recognised text
                      Container(
                         width: double.infinity,
                         padding: const EdgeInsets.all(12),
                         decoration: BoxDecoration(
                           color: Colors.grey[100],
                           borderRadius: BorderRadius.circular(8),
                           border: Border.all(color: Colors.grey[300]!),
                         ),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             const Text('Recognized Text:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                             const SizedBox(height: 4),
                             Text(_currentText, style: const TextStyle(fontStyle: FontStyle.italic)),
                           ],
                         ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
            ],

            // Features Section (Kept as requested mostly)
            _buildFeaturesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    final features = [
      {'title': 'AI-Powered', 'desc': 'Uses Perplexity AI for intelligent parsing'},
      {'title': 'Edit & Correct', 'desc': 'Edit any detected information'},
      {'title': 'Natural Speech', 'desc': 'Speak naturally about your livestock'},
      {'title': 'Mobile Friendly', 'desc': 'Works great on mobile devices'},
      {'title': 'Smart Extraction', 'desc': 'AI extracts all relevant information'},
      {'title': 'Offline Capable', 'desc': 'Works without internet connection'},
      {'title': 'High Accuracy', 'desc': 'AI understands context and relationships'},
      {'title': 'AI Understanding', 'desc': 'Comprehends complex speech patterns'},
    ];

    return FarmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🚀', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Voice Input Features',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: features.map((feature) {
                  return SizedBox(
                    width: isWide ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_box, color: FarmColors.success, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.bodyMedium,
                              children: [
                                TextSpan(
                                  text: '${feature['title']}: ',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(text: feature['desc']),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget expandedInfoText(BuildContext context) {
    return Expanded(
      child: Text(
        'How it works: Click the microphone button and speak naturally about your livestock. Our AI-powered system will parse relevant info.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: FarmColors.dark),
      ),
    );
  }

  Widget _buildInputSection() {
    return FarmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Try Voice Input',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Click the button below to start voice input.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: FarmColors.grey),
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: double.infinity,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: ElevatedButton.icon(
                  onPressed: _showVoiceInputModal, // New Method
                  icon: const Icon(Icons.mic),
                  label: const Text('Start Voice Input'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FarmColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 4,
                    shadowColor: FarmColors.primaryGreen.withOpacity(0.4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamplesSection() {
    return FarmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Example Phrases',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
           const SizedBox(height: 8),
           Text(
             'Tap to try:',
             style: Theme.of(context).textTheme.bodySmall?.copyWith(color: FarmColors.grey),
           ),
           const SizedBox(height: 12),
           ..._examplePhrases.map((phrase) => 
             InkWell(
               onTap: () => _processExampleClick(phrase),
               child: Container(
                 width: double.infinity,
                 margin: const EdgeInsets.only(bottom: 8),
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   color: Colors.grey[50],
                   border: Border.all(color: Colors.grey[200]!),
                   borderRadius: BorderRadius.circular(8),
                 ),
                 child: Text(
                   '"$phrase"',
                   style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
                 ),
               ),
             )
           ).toList(),
        ],
      ),
    );
  }

  Widget _buildGuideItem(String title, String examples) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: FarmColors.primaryGreen)),
          const SizedBox(height: 4),
          Container(
             padding: const EdgeInsets.all(8),
             decoration: BoxDecoration(
               color: Colors.grey[50],
               borderRadius: BorderRadius.circular(4),
             ),
             child: Text(examples, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _DataChip extends StatelessWidget {
  final String label;
  final String value;
  
  const _DataChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
       decoration: BoxDecoration(
         color: FarmColors.primaryGreen.withOpacity(0.1),
         borderRadius: BorderRadius.circular(20),
         border: Border.all(color: FarmColors.primaryGreen.withOpacity(0.3)),
       ),
       child: Row(
         mainAxisSize: MainAxisSize.min,
         children: [
           Text(
             label.replaceAll('_', ' ').toUpperCase(),
             style: const TextStyle(
               color: FarmColors.primaryGreen,
               fontWeight: FontWeight.bold,
               fontSize: 10,
             ),
           ),
           const SizedBox(width: 8),
           Text(
             value,
             style: const TextStyle(fontWeight: FontWeight.w600),
           ),
         ],
       ),
    );
  }
}
