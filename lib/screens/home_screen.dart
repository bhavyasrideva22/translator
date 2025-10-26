import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/translation.dart';
import '../services/translation_service.dart';
import '../services/speech_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/theme_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  final TranslationService _translationService = TranslationService();
  final StorageService _storageService = StorageService();
  SpeechService? _speechService;
  
  String _sourceLanguage = 'en';
  String _targetLanguage = 'es';
  String _translatedText = '';
  bool _isTranslating = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    _speechService = SpeechService();
    await _speechService!.initialize();
  }

  Future<void> _translate() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showSnackBar('Please enter text to translate');
      return;
    }

    setState(() => _isTranslating = true);

    try {
      final translated = await _translationService.translateText(
        text: text,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
      );

      final translation = Translation(
        originalText: text,
        translatedText: translated,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
        timestamp: DateTime.now(),
      );

      await _storageService.saveTranslation(translation);

      setState(() {
        _translatedText = translated;
        _isTranslating = false;
      });
    } catch (e) {
      setState(() => _isTranslating = false);
      _showSnackBar('Translation failed: $e');
    }
  }

  Future<void> _listenToSpeech() async {
    if (_speechService == null || !_speechService!.isAvailable) {
      _showSnackBar('Speech recognition not available');
      return;
    }

    setState(() => _isListening = true);

    await _speechService!.listen(
      onResult: (text) {
        setState(() {
          _textController.text = text;
          _isListening = false;
        });
        _translate();
      },
      onError: () {
        setState(() => _isListening = false);
        _showSnackBar('Speech recognition failed');
      },
    );
  }

  void _speakTranslation() {
    if (_translatedText.isEmpty) return;
    _speechService?.speak(_translatedText);
  }

  void _copyTranslation() {
    if (_translatedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _translatedText));
    _showSnackBar('Copied to clipboard!');
  }

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
      _translatedText = '';
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _speechService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LinguaFlow'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Language Selectors
            _buildLanguageSelector(),
            const SizedBox(height: 20),
            
            // Swap Button
            Align(
              child: IconButton(
                icon: const Icon(Icons.swap_horiz),
                onPressed: _swapLanguages,
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Input Field
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'From: ${AppConstants.getLanguageName(_sourceLanguage)}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _isListening ? Icons.mic : Icons.mic_none,
                            color: _isListening ? Colors.red : Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: _isListening ? null : _listenToSpeech,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Type or speak to translate...',
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Translate Button
            ElevatedButton.icon(
              onPressed: _isTranslating ? null : _translate,
              icon: _isTranslating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.translate),
              label: const Text('Translate'),
            ),
            const SizedBox(height: 20),

            // Result
            if (_translatedText.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'To: ${AppConstants.getLanguageName(_targetLanguage)}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            onPressed: _copyTranslation,
                            tooltip: 'Copy',
                          ),
                          IconButton(
                            icon: const Icon(Icons.volume_up),
                            onPressed: _speakTranslation,
                            tooltip: 'Speak',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _translatedText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Row(
      children: [
        Expanded(
          child: Card(
            child: DropdownButtonFormField<String>(
              value: _sourceLanguage,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                border: InputBorder.none,
              ),
              items: AppConstants.languages.map((lang) {
                return DropdownMenuItem(
                  value: lang['code'],
                  child: Text(lang['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _sourceLanguage = value);
                }
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            child: DropdownButtonFormField<String>(
              value: _targetLanguage,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                border: InputBorder.none,
              ),
              items: AppConstants.languages.map((lang) {
                return DropdownMenuItem(
                  value: lang['code'],
                  child: Text(lang['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _targetLanguage = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
