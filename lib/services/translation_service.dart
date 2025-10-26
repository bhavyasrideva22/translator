import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/translation.dart';
import '../utils/constants.dart';

class TranslationService {
  // Translation function using MyMemory Translation API (free, no API key required)
  Future<String> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    if (text.isEmpty) return '';

    // If same language, return original text
    if (sourceLanguage == targetLanguage) {
      return text;
    }

    try {
      // Handle zh-TW separately
      String from = sourceLanguage == 'zh-TW' ? 'zh' : sourceLanguage;
      String to = targetLanguage == 'zh-TW' ? 'zh' : targetLanguage;

      // Use MyMemory Translation API (free, no API key required)
      final response = await http.get(
        Uri.parse(
          'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$from|$to',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['responseStatus'] == 200 && data['responseData'] != null) {
          String translatedText = data['responseData']['translatedText'];
          
          // Clean up the translation (sometimes the API returns HTML entities)
          translatedText = translatedText
              .replaceAll('&quot;', '"')
              .replaceAll('&amp;', '&')
              .replaceAll('&lt;', '<')
              .replaceAll('&gt;', '>')
              .replaceAll('&nbsp;', ' ');
              
          return translatedText;
        } else {
          return _getFallbackTranslation(text, sourceLanguage, targetLanguage);
        }
      } else {
        return _getFallbackTranslation(text, sourceLanguage, targetLanguage);
      }
    } catch (e) {
      print('Translation error: $e');
      return _getFallbackTranslation(text, sourceLanguage, targetLanguage);
    }
  }

  // Fallback translation when API fails
  String _getFallbackTranslation(String text, String sourceLanguage, String targetLanguage) {
    // Return the text with a note that it's a mock translation
    return '[${AppConstants.getLanguageName(targetLanguage)}] $text';
  }

  Translation createTranslation({
    required String originalText,
    required String translatedText,
    required String sourceLanguage,
    required String targetLanguage,
  }) {
    return Translation(
      originalText: originalText,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      timestamp: DateTime.now(),
    );
  }
}

