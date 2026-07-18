import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkItem {
  final String id;
  final String type; // 'question', 'career_tip', 'resume_suggestion'
  final String title;
  final String content;
  final String? supplementary; // e.g. Ideal Answer, Reason for change
  final DateTime savedAt;

  BookmarkItem({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.supplementary,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'content': content,
      'supplementary': supplementary,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    return BookmarkItem(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      supplementary: json['supplementary'] as String?,
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }
}

class BookmarkNotifier extends StateNotifier<List<BookmarkItem>> {
  BookmarkNotifier() : super([]) {
    _loadBookmarks();
  }

  static const String _prefsKey = 'saved_bookmarks_json';
  SharedPreferences? _prefs;

  Future<void> _loadBookmarks() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final savedStrings = _prefs?.getStringList(_prefsKey) ?? [];
      
      if (savedStrings.isNotEmpty) {
        state = savedStrings.map((str) {
          final Map<String, dynamic> decoded = jsonDecode(str) as Map<String, dynamic>;
          return BookmarkItem.fromJson(decoded);
        }).toList();
      }
    } catch (_) {
      // SharedPreferences failure fallback
    }
  }

  Future<void> addBookmark({
    required String type,
    required String title,
    required String content,
    String? supplementary,
  }) async {
    final newItem = BookmarkItem(
      id: '${type}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      title: title,
      content: content,
      supplementary: supplementary,
      savedAt: DateTime.now(),
    );

    // Prevent duplicate entries of the same content
    if (state.any((item) => item.content == content && item.type == type)) {
      return;
    }

    state = [...state, newItem];
    await _saveToPrefs();
  }

  Future<void> removeBookmark(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _saveToPrefs();
  }

  Future<void> removeBookmarkByContent(String content, String type) async {
    state = state.where((item) => !(item.content == content && item.type == type)).toList();
    await _saveToPrefs();
  }

  bool isBookmarked(String content, String type) {
    return state.any((item) => item.content == content && item.type == type);
  }

  Future<void> _saveToPrefs() async {
    if (_prefs != null) {
      final savedStrings = state.map((item) => jsonEncode(item.toJson())).toList();
      await _prefs!.setStringList(_prefsKey, savedStrings);
    }
  }
}

final bookmarkProvider = StateNotifierProvider<BookmarkNotifier, List<BookmarkItem>>((ref) {
  return BookmarkNotifier();
});
