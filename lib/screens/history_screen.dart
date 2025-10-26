import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/translation.dart';
import '../services/storage_service.dart';
import '../services/speech_service.dart';
import '../utils/constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storageService = StorageService();
  final SpeechService _speechService = SpeechService();
  List<Translation> _translations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTranslations();
    _initializeServices();
  }


  Future<void> _initializeServices() async {
    await _speechService.initialize();
  }

  Future<void> _loadTranslations() async {
    setState(() => _isLoading = true);
    final translations = await _storageService.getTranslations();
    setState(() {
      _translations = translations;
      _isLoading = false;
    });
  }

  void refreshHistory() {
    _loadTranslations();
  }

  Future<void> _deleteTranslation(Translation translation) async {
    await _storageService.deleteTranslation(translation);
    _loadTranslations();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Translation deleted')),
      );
    }
  }

  void _copyTranslation(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard!')),
      );
    }
  }

  void _speakTranslation(String text) {
    _speechService.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (_translations.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear All History?'),
                    content: const Text('This will delete all your translations.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Clear', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                
                if (confirmed == true) {
                  await _storageService.clearHistory();
                  _loadTranslations();
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _translations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No translation history',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTranslations,
                  child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _translations.length,
                  itemBuilder: (context, index) {
                    final translation = _translations[index];
                    return Dismissible(
                      key: Key(translation.timestamp.toIso8601String()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _deleteTranslation(translation),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => _TranslationDetailsDialog(
                                translation: translation,
                                onCopy: _copyTranslation,
                                onSpeak: _speakTranslation,
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppConstants.getLanguageName(translation.sourceLanguage),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            translation.originalText,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppConstants.getLanguageName(translation.targetLanguage),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            translation.translatedText,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF4A8FE7),
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatTimestamp(translation.timestamp),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.copy, size: 18),
                                      onPressed: () => _copyTranslation(translation.translatedText),
                                      tooltip: 'Copy',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.volume_up, size: 18),
                                      onPressed: () => _speakTranslation(translation.translatedText),
                                      tooltip: 'Speak',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                  ),
                ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

class _TranslationDetailsDialog extends StatelessWidget {
  final Translation translation;
  final Function(String) onCopy;
  final Function(String) onSpeak;

  const _TranslationDetailsDialog({
    required this.translation,
    required this.onCopy,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(AppConstants.getLanguageName(translation.sourceLanguage), style: const TextStyle(fontSize: 12, color: Colors.grey))),
                  const Icon(Icons.swap_horiz, size: 16),
                  Expanded(child: Text(AppConstants.getLanguageName(translation.targetLanguage), style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.right)),
                ],
              ),
              const SizedBox(height: 12),
              Text(translation.originalText, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              Text(translation.translatedText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF4A8FE7))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                    onPressed: () => onCopy(translation.translatedText),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Speak'),
                    onPressed: () => onSpeak(translation.translatedText),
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

