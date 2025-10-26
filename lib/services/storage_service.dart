import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/translation.dart';

class StorageService {
  static const String _translationsKey = 'translations';
  static const String _favoritesKey = 'favorites';

  Future<void> saveTranslation(Translation translation) async {
    final prefs = await SharedPreferences.getInstance();
    final translations = await getTranslations();
    
    // Add new translation at the beginning
    translations.insert(0, translation);
    
    // Keep only last 100 translations
    if (translations.length > 100) {
      translations.removeRange(100, translations.length);
    }
    
    final jsonList = translations.map((t) => t.toJson()).toList();
    await prefs.setString(_translationsKey, jsonEncode(jsonList));
  }

  Future<List<Translation>> getTranslations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_translationsKey);
    
    if (jsonString == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Translation.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteTranslation(Translation translation) async {
    final prefs = await SharedPreferences.getInstance();
    final translations = await getTranslations();
    
    translations.removeWhere((t) => t.timestamp == translation.timestamp);
    
    final jsonList = translations.map((t) => t.toJson()).toList();
    await prefs.setString(_translationsKey, jsonEncode(jsonList));
  }

  Future<void> toggleFavorite(Translation translation) async {
    final prefs = await SharedPreferences.getInstance();
    final translations = await getTranslations();
    
    final index = translations.indexWhere((t) => t.timestamp == translation.timestamp);
    if (index != -1) {
      translations[index] = translations[index].copyWith(
        isFavorite: !translations[index].isFavorite,
      );
      
      final jsonList = translations.map((t) => t.toJson()).toList();
      await prefs.setString(_translationsKey, jsonEncode(jsonList));
    }
  }

  Future<List<Translation>> getFavoriteTranslations() async {
    final translations = await getTranslations();
    return translations.where((t) => t.isFavorite).toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_translationsKey);
  }
}

