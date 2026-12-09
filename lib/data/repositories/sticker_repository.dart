import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/models/category.dart';
import 'package:stickr/data/models/sticker.dart';
import 'package:stickr/data/models/page_layout.dart';

/// Loads and queries sticker data for the currently active album.
///
/// Usage:
///   await StickerRepository.loadAlbum(album);
///   final stickers = StickerRepository.stickersForPage(1);
class StickerRepository {
  StickerRepository._();

  static Album? _activeAlbum;
  static List<Sticker> _stickers = [];
  static List<Category> _categories = [];
  static List<PageLayout> _pages = [];
  static int _loadGeneration = 0;

  /// Cache of per-album counts (survives album switches).
  static final Map<String, int> _albumTotalStickers = {};
  static final Map<String, int> _albumTotalCategories = {};
  static final Map<String, int> _albumTotalPages = {};

  static Album? get activeAlbum => _activeAlbum;
  static List<Category> get categories => _categories;
  static int get totalStickers => _stickers.length;
  static int get totalPages => _pages.length;
  static bool get isLoaded => _activeAlbum != null;

  /// Get cached counts for any album that was previously loaded.
  static int? totalStickersForAlbum(String albumId) =>
      _albumTotalStickers[albumId];
  static int? totalCategoriesForAlbum(String albumId) =>
      _albumTotalCategories[albumId];
  static int? totalPagesForAlbum(String albumId) => _albumTotalPages[albumId];

  static Future<Map<String, dynamic>> _readAlbumData(Album album) async {
    final jsonStr = await rootBundle.loadString(album.dataAsset);
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    _albumTotalStickers[album.id] = (data['stickers'] as List).length;
    _albumTotalCategories[album.id] = (data['categories'] as List).length;
    _albumTotalPages[album.id] = (data['pages'] as List).length;
    return data;
  }

  /// Read overview counts without changing the selected album.
  static Future<void> loadAlbumCounts(Album album) async {
    if (_albumTotalStickers.containsKey(album.id)) return;
    await _readAlbumData(album);
  }

  /// Activate an album unless a newer selection or clear supersedes this load.
  /// Returns false when the caller must abandon its pending navigation.
  static Future<bool> loadAlbum(Album album) async {
    final generation = ++_loadGeneration;
    if (_activeAlbum?.id == album.id) return true;

    final data = await _readAlbumData(album);
    if (generation != _loadGeneration) return false;

    final categories = (data['categories'] as List)
        .map((c) => Category.fromJson(c as Map<String, dynamic>))
        .toList();

    final pages = (data['pages'] as List)
        .map((p) => PageLayout.fromJson(p as Map<String, dynamic>))
        .toList();

    final stickers = (data['stickers'] as List)
        .map((s) => Sticker.fromJson(s as Map<String, dynamic>))
        .toList();

    _categories = categories;
    _pages = pages;
    _stickers = stickers;
    _activeAlbum = album;
    return true;
  }

  /// All stickers on a given page.
  static List<Sticker> stickersForPage(int page) =>
      _stickers.where((s) => s.page == page).toList();

  /// All stickers belonging to a category.
  static List<Sticker> stickersForCategory(int categoryId) =>
      _stickers.where((s) => s.categoryId == categoryId).toList();

  /// Page layout definition for a page number.
  static PageLayout layoutForPage(int page) =>
      _pages.firstWhere((p) => p.page == page);

  /// 0-indexed page index for jumping to a category's first page.
  static int firstPageIndexForCategory(int categoryId) {
    final idx = _pages.indexWhere((p) => p.categoryId == categoryId);
    return idx >= 0 ? idx : 0;
  }

  /// Get category by ID.
  static Category categoryById(int id) =>
      _categories.firstWhere((c) => c.id == id);

  /// Clear loaded data (e.g. when switching albums).
  static void clear() {
    _loadGeneration++;
    _activeAlbum = null;
    _stickers = [];
    _categories = [];
    _pages = [];
  }
}
