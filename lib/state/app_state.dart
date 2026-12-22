import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs, {
    required bool dark,
    required Set<String> favorites,
    required StudentProfile profile,
    required List<SavedCalculation> saved,
    required List<String> compare,
    required Map<String, int> mcqBest,
  })  : _dark = dark,
        _favorites = favorites,
        _profile = profile,
        _saved = saved,
        _compare = compare,
        _mcqBest = mcqBest;

  final SharedPreferences _prefs;
  bool _dark;
  Set<String> _favorites;
  StudentProfile _profile;
  List<SavedCalculation> _saved;
  List<String> _compare;
  Map<String, int> _mcqBest;

  static const _kDark = 'ug.dark';
  static const _kFavs = 'ug.favorites';
  static const _kProfile = 'ug.profile';
  static const _kSaved = 'ug.saved';
  static const _kCompare = 'ug.compare';
  static const _kMcqBest = 'ug.mcqBest';

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final profile = prefs.getString(_kProfile);
    final saved = prefs.getString(_kSaved);
    final compare = prefs.getStringList(_kCompare);
    final mcqRaw = prefs.getString(_kMcqBest);
    return AppState._(
      prefs,
      dark: prefs.getBool(_kDark) ?? false,
      favorites: (prefs.getStringList(_kFavs) ?? const []).toSet(),
      profile: profile == null
          ? StudentProfile()
          : StudentProfile.fromJson((jsonDecode(profile) as Map).cast<String, dynamic>()),
      saved: saved == null
          ? []
          : (jsonDecode(saved) as List)
              .map((e) => SavedCalculation.fromJson((e as Map).cast<String, dynamic>()))
              .toList(),
      compare: compare ?? ['nust', 'fast', 'comsats'],
      mcqBest: mcqRaw == null
          ? {}
          : (jsonDecode(mcqRaw) as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
    );
  }

  bool get dark => _dark;
  Set<String> get favorites => _favorites;
  StudentProfile get profile => _profile;
  List<SavedCalculation> get saved => List.unmodifiable(_saved);
  List<String> get compare => List.unmodifiable(_compare);
  Map<String, int> get mcqBest => Map.unmodifiable(_mcqBest);

  int? bestMcqScore(String universityId) => _mcqBest[universityId];

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(_kDark, value);
  }

  Future<void> toggleDark() => setDark(!_dark);

  bool isFavorite(String id) => _favorites.contains(id);

  Future<void> toggleFavorite(String id) async {
    if (!_favorites.remove(id)) _favorites.add(id);
    notifyListeners();
    await _prefs.setStringList(_kFavs, _favorites.toList());
  }

  Future<void> updateProfile(StudentProfile profile) async {
    _profile = profile;
    notifyListeners();
    await _prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<void> saveCalculation(SavedCalculation calculation) async {
    _saved.insert(0, calculation);
    notifyListeners();
    await _prefs.setString(_kSaved, jsonEncode(_saved.map((e) => e.toJson()).toList()));
  }

  Future<void> deleteCalculation(String id) async {
    _saved.removeWhere((e) => e.id == id);
    notifyListeners();
    await _prefs.setString(_kSaved, jsonEncode(_saved.map((e) => e.toJson()).toList()));
  }

  Future<void> setCompare(List<String> ids) async {
    _compare = ids.take(3).toList();
    notifyListeners();
    await _prefs.setStringList(_kCompare, _compare);
  }

  Future<void> recordMcqResult(String universityId, int correct, int total) async {
    if (total <= 0) return;
    final percent = ((correct / total) * 100).round().clamp(0, 100);
    final previous = _mcqBest[universityId];
    if (previous != null && previous >= percent) return;
    _mcqBest[universityId] = percent;
    notifyListeners();
    await _prefs.setString(_kMcqBest, jsonEncode(_mcqBest));
  }

  Future<void> clearLocalData() async {
    await _prefs.clear();
    _favorites = {};
    _saved = [];
    _compare = ['nust', 'fast', 'comsats'];
    _mcqBest = {};
    _profile = StudentProfile();
    _dark = false;
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'profile': _profile.toJson(),
        'favorites': _favorites.toList(),
        'savedCalculations': _saved.map((e) => e.toJson()).toList(),
        'compare': _compare,
        'mcqBestScores': _mcqBest,
      });
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}
