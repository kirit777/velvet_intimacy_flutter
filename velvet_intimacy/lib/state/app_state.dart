import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/session_models.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool isInitialized = false;
  bool hasSeenIntro = false;
  bool isAgeVerified = false;
  bool isUnlocked = true;

  String languageCode = 'en';
  String partnerOne = 'You';
  String partnerTwo = 'Partner';

  // Discreet mode: 'classic' | 'discreet' | 'minimal'
  String discreetMode = 'classic';
  bool pinEnabled = false;
  String pinCode = '';
  bool biometricEnabled = false;
  bool blurImages = false;
  bool hideInSwitcher = true;
  bool hapticsEnabled = true;

  // Pose tracking
  final Set<int> wishlistIds = {};
  final Set<int> triedIds = {};
  final Map<int, String> poseNotes = {};

  // Session checklist & bucket list
  List<ChecklistItem> checklist = [
    const ChecklistItem(id: 'c1', title: 'Dim lights or light a scented candle'),
    const ChecklistItem(id: 'c2', title: 'Set phones to Do Not Disturb'),
    const ChecklistItem(id: 'c3', title: 'Queue a slow, warm playlist'),
    const ChecklistItem(id: 'c4', title: '5 minutes of unhurried massage'),
  ];
  List<String> customIdeas = [
    'Try a blindfolded sensory warm-up',
    'Let the Random Pose wheel pick twice tonight',
  ];

  // Session timer
  int selectedMinutes = 15;
  int remainingSeconds = 15 * 60;
  bool isTimerRunning = false;
  Timer? _timer;

  AppLanguage get currentLanguage => AppLocalizations.byCode(languageCode);
  bool get isRtl => currentLanguage.isRtl;
  bool get hasAnyLockEnabled =>
      (pinEnabled && pinCode.length == 4) || biometricEnabled;

  String t(String key) => AppLocalizations.tr(languageCode, key);

  String get appDisplayTitle {
    switch (discreetMode) {
      case 'discreet':
        return 'Daily Journal';
      case 'minimal':
        return 'V.';
      default:
        return 'Velvet';
    }
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    hasSeenIntro = _prefs?.getBool('has_seen_intro') ?? false;
    isAgeVerified = _prefs?.getBool('age_verified') ?? false;
    languageCode = _prefs?.getString('language_code') ?? 'en';
    partnerOne = _prefs?.getString('partner_one') ?? 'You';
    partnerTwo = _prefs?.getString('partner_two') ?? 'Partner';
    discreetMode = _prefs?.getString('discreet_mode') ?? 'classic';
    pinEnabled = _prefs?.getBool('pin_enabled') ?? false;
    pinCode = _prefs?.getString('pin_code') ?? '';
    biometricEnabled = _prefs?.getBool('biometric_enabled') ?? false;
    blurImages = _prefs?.getBool('blur_images') ?? false;
    hideInSwitcher = _prefs?.getBool('hide_in_switcher') ?? true;
    hapticsEnabled = _prefs?.getBool('haptics_enabled') ?? true;

    final wishRaw = _prefs?.getStringList('wishlist_ids') ?? ['1', '5', '12'];
    wishlistIds
      ..clear()
      ..addAll(wishRaw.map(int.parse));

    final triedRaw = _prefs?.getStringList('tried_ids') ?? [];
    triedIds
      ..clear()
      ..addAll(triedRaw.map(int.parse));

    final notesRaw = _prefs?.getString('pose_notes');
    if (notesRaw != null && notesRaw.isNotEmpty) {
      final decoded = jsonDecode(notesRaw) as Map<String, dynamic>;
      poseNotes
        ..clear()
        ..addAll(decoded.map((k, v) => MapEntry(int.parse(k), v.toString())));
    }

    final checkRaw = _prefs?.getString('checklist');
    if (checkRaw != null && checkRaw.isNotEmpty) {
      final list = jsonDecode(checkRaw) as List<dynamic>;
      checklist = list
          .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final ideasRaw = _prefs?.getStringList('custom_ideas');
    if (ideasRaw != null) {
      customIdeas = List<String>.from(ideasRaw);
    }

    isUnlocked = !hasAnyLockEnabled;
    isInitialized = true;
    notifyListeners();
  }

  void triggerHaptic({bool heavy = false}) {
    if (!hapticsEnabled) return;
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> setLanguage(String code) async {
    languageCode = code;
    triggerHaptic();
    await _prefs?.setString('language_code', code);
    notifyListeners();
  }

  Future<void> completeIntro() async {
    hasSeenIntro = true;
    await _prefs?.setBool('has_seen_intro', true);
    notifyListeners();
  }

  Future<void> completeOnboarding(String p1, String p2) async {
    isAgeVerified = true;
    partnerOne = p1.trim().isEmpty ? 'You' : p1.trim();
    partnerTwo = p2.trim().isEmpty ? 'Partner' : p2.trim();
    await _prefs?.setBool('age_verified', true);
    await _prefs?.setString('partner_one', partnerOne);
    await _prefs?.setString('partner_two', partnerTwo);
    notifyListeners();
  }

  Future<void> updatePartners(String p1, String p2) async {
    partnerOne = p1.trim().isEmpty ? 'You' : p1.trim();
    partnerTwo = p2.trim().isEmpty ? 'Partner' : p2.trim();
    await _prefs?.setString('partner_one', partnerOne);
    await _prefs?.setString('partner_two', partnerTwo);
    notifyListeners();
  }

  Future<bool> canUseBiometrics() async {
    if (kIsWeb) return false;
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported || canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    if (kIsWeb) return false;
    try {
      final available = await canUseBiometrics();
      if (!available) return false;
      final authenticated = await _localAuth.authenticate(
        localizedReason: t('tap_to_unlock'),
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (authenticated) {
        triggerHaptic(heavy: true);
        unlockApp();
      }
      return authenticated;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setBiometricEnabled(bool value) async {
    if (value) {
      final supported = await canUseBiometrics();
      if (!supported) {
        // Still allow saving preference cleanly on simulators/web with clear feedback
        biometricEnabled = false;
        await _prefs?.setBool('biometric_enabled', false);
        notifyListeners();
        return false;
      }
      final verified = await authenticateWithBiometrics();
      if (!verified) return false;
    }
    biometricEnabled = value;
    await _prefs?.setBool('biometric_enabled', value);
    notifyListeners();
    return true;
  }

  void unlockApp() {
    isUnlocked = true;
    notifyListeners();
  }

  void lockAppIfEnabled() {
    if (hasAnyLockEnabled) {
      isUnlocked = false;
      notifyListeners();
    }
  }

  Future<void> setPin(String code) async {
    pinCode = code;
    pinEnabled = true;
    isUnlocked = true;
    await _prefs?.setString('pin_code', code);
    await _prefs?.setBool('pin_enabled', true);
    notifyListeners();
  }

  Future<void> disablePin() async {
    pinEnabled = false;
    if (!biometricEnabled) isUnlocked = true;
    await _prefs?.setBool('pin_enabled', false);
    notifyListeners();
  }

  Future<void> setDiscreetMode(String mode) async {
    discreetMode = mode;
    triggerHaptic();
    await _prefs?.setString('discreet_mode', mode);
    notifyListeners();
  }

  Future<void> setBlurImages(bool value) async {
    blurImages = value;
    triggerHaptic();
    await _prefs?.setBool('blur_images', value);
    notifyListeners();
  }

  Future<void> setHideInSwitcher(bool value) async {
    hideInSwitcher = value;
    triggerHaptic();
    await _prefs?.setBool('hide_in_switcher', value);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    await _prefs?.setBool('haptics_enabled', value);
    notifyListeners();
  }

  Future<void> toggleWishlist(int poseId) async {
    triggerHaptic();
    if (wishlistIds.contains(poseId)) {
      wishlistIds.remove(poseId);
    } else {
      wishlistIds.add(poseId);
    }
    await _prefs?.setStringList(
      'wishlist_ids',
      wishlistIds.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  Future<void> addToWishlist(int poseId) async {
    if (!wishlistIds.contains(poseId)) {
      wishlistIds.add(poseId);
      await _prefs?.setStringList(
        'wishlist_ids',
        wishlistIds.map((e) => e.toString()).toList(),
      );
      notifyListeners();
    }
  }

  Future<void> toggleTried(int poseId) async {
    triggerHaptic();
    if (triedIds.contains(poseId)) {
      triedIds.remove(poseId);
    } else {
      triedIds.add(poseId);
    }
    await _prefs?.setStringList(
      'tried_ids',
      triedIds.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  Future<void> savePoseNote(int poseId, String note) async {
    if (note.trim().isEmpty) {
      poseNotes.remove(poseId);
    } else {
      poseNotes[poseId] = note.trim();
    }
    final encoded = jsonEncode(
      poseNotes.map((k, v) => MapEntry(k.toString(), v)),
    );
    await _prefs?.setString('pose_notes', encoded);
    notifyListeners();
  }

  Future<void> toggleChecklistItem(String id) async {
    triggerHaptic();
    checklist = checklist
        .map((e) => e.id == id ? e.copyWith(completed: !e.completed) : e)
        .toList();
    await _saveChecklist();
    notifyListeners();
  }

  Future<void> _saveChecklist() async {
    await _prefs?.setString(
      'checklist',
      jsonEncode(checklist.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addCustomIdea(String text) async {
    if (text.trim().isEmpty) return;
    triggerHaptic();
    customIdeas = [text.trim(), ...customIdeas];
    await _prefs?.setStringList('custom_ideas', customIdeas);
    notifyListeners();
  }

  Future<void> removeCustomIdea(int index) async {
    triggerHaptic();
    customIdeas.removeAt(index);
    await _prefs?.setStringList('custom_ideas', customIdeas);
    notifyListeners();
  }

  void setTimerMinutes(int minutes) {
    triggerHaptic();
    _timer?.cancel();
    isTimerRunning = false;
    selectedMinutes = minutes;
    remainingSeconds = minutes * 60;
    notifyListeners();
  }

  void toggleTimer() {
    triggerHaptic(heavy: true);
    if (isTimerRunning) {
      _timer?.cancel();
      isTimerRunning = false;
      notifyListeners();
      return;
    }
    if (remainingSeconds <= 0) {
      remainingSeconds = selectedMinutes * 60;
    }
    isTimerRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        isTimerRunning = false;
        triggerHaptic(heavy: true);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void resetTimer() {
    triggerHaptic();
    _timer?.cancel();
    isTimerRunning = false;
    remainingSeconds = selectedMinutes * 60;
    notifyListeners();
  }

  String get formattedTimer {
    final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  double get timerProgress {
    final total = selectedMinutes * 60;
    if (total <= 0) return 0;
    return 1.0 - (remainingSeconds / total);
  }

  Future<void> resetAllData() async {
    triggerHaptic(heavy: true);
    wishlistIds.clear();
    triedIds.clear();
    poseNotes.clear();
    customIdeas.clear();
    checklist = checklist.map((e) => e.copyWith(completed: false)).toList();
    resetTimer();
    await _prefs?.remove('wishlist_ids');
    await _prefs?.remove('tried_ids');
    await _prefs?.remove('pose_notes');
    await _prefs?.remove('custom_ideas');
    await _saveChecklist();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}