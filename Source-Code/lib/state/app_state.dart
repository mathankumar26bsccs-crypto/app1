import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/sample_catalog.dart';
import '../db/repository.dart';
import '../models/assessment_result.dart';
import '../models/enums.dart';
import '../models/pet_food_product.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../services/preferences_service.dart';
import '../services/suitability_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    required AppRepository repository,
    PreferencesService? preferences,
  }) : _repo = repository,
       _prefs = preferences;

  final AppRepository _repo;
  final PreferencesService? _prefs;
  final Uuid _uuid = const Uuid();

  static const int maxCompareCount = 3;

  bool _isLoading = true;
  String? _storageError;
  int _currentTab = 0;

  List<PetProfile> _pets = [];
  List<PetFoodProduct> _products = [];
  List<String> _compareIds = [];
  ThemeMode _themeMode = ThemeMode.system;
  String _currencySymbol = '₹';

  bool get isLoading => _isLoading;
  String? get storageError => _storageError;
  int get currentTab => _currentTab;

  List<PetProfile> get pets => List.unmodifiable(_pets);
  List<PetFoodProduct> get products => List.unmodifiable(_products);
  List<String> get compareIds => List.unmodifiable(_compareIds);
  ThemeMode get themeMode => _themeMode;
  String get currencySymbol => _currencySymbol;

  PetProfile? get activePet {
    if (_pets.isEmpty) return null;
    for (final p in _pets) {
      if (p.isActive) return p;
    }
    return _pets.first;
  }

  List<PetFoodProduct> get compareProducts => _compareIds
      .map((id) => findProduct(id))
      .whereType<PetFoodProduct>()
      .toList();

  List<PetFoodProduct> get recentProducts =>
      _products.take(5).toList(growable: false);

  PetFoodProduct? findProduct(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  SuitabilityAssessment assess(PetFoodProduct product, {PetProfile? pet}) {
    return SuitabilityService.evaluate(product, activePet: pet ?? activePet);
  }

  void setTab(int index) {
    if (_currentTab == index) return;
    _currentTab = index;
    notifyListeners();
  }

  Future<void> initialize() async {
    _isLoading = true;
    _storageError = null;
    notifyListeners();

    try {
      _themeMode = _prefs?.themeMode ?? ThemeMode.system;
      _currencySymbol = _prefs?.currencySymbol ?? '₹';
      _compareIds = List.of(_prefs?.compareProductIds ?? const []);

      _pets = await _repo.getPets();
      _products = await _repo.getProducts();

      // Seed clearly labeled sample demo data only once on fresh install.
      if (_products.isEmpty && !(_prefs?.hasSeededDemo ?? false)) {
        for (final demo in SampleCatalog.seedDemoProducts()) {
          await _repo.upsertProduct(demo);
        }
        await _prefs?.markSeededDemo();
        _products = await _repo.getProducts();
      }

      // Drop stale compare IDs.
      _compareIds.removeWhere((id) => findProduct(id) == null);
    } catch (e) {
      _storageError = 'Local storage error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Pet Profile management ---

  Future<PetProfile> savePet({
    String? id,
    required String name,
    required PetSpecies species,
    required LifeStage lifeStage,
    int? ageMonths,
    double? weightKg,
    List<String> ownerSensitivities = const [],
    String notes = '',
    bool makeActive = true,
  }) async {
    final now = DateTime.now();
    final existing = id == null
        ? null
        : _pets.cast<PetProfile?>().firstWhere(
            (p) => p?.id == id,
            orElse: () => null,
          );
    final pet = PetProfile(
      id: id ?? _uuid.v4(),
      name: name.trim(),
      species: species,
      lifeStage: lifeStage,
      ageMonths: ageMonths,
      weightKg: weightKg,
      ownerSensitivities: ownerSensitivities
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      notes: notes.trim(),
      isActive: existing?.isActive ?? (_pets.isEmpty || makeActive),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await _repo.upsertPet(pet);
      if (makeActive || _pets.isEmpty) {
        await _repo.setActivePet(pet.id);
      }
      _pets = await _repo.getPets();
      _storageError = null;
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not save pet profile: $e';
      notifyListeners();
    }
    return pet;
  }

  Future<void> selectActivePet(String petId) async {
    try {
      await _repo.setActivePet(petId);
      _pets = await _repo.getPets();
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not switch active pet: $e';
      notifyListeners();
    }
  }

  Future<void> deletePet(String petId) async {
    try {
      await _repo.deletePet(petId);
      _pets = await _repo.getPets();
      if (_pets.isNotEmpty && !_pets.any((p) => p.isActive)) {
        await _repo.setActivePet(_pets.first.id);
        _pets = await _repo.getPets();
      }
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not delete pet profile: $e';
      notifyListeners();
    }
  }

  // --- Food products & scan history ---

  Future<PetFoodProduct> saveProduct(
    PetFoodProduct product, {
    bool logScanRecord = true,
  }) async {
    final now = DateTime.now();
    final updated = product.copyWith(
      id: product.id.isEmpty ? _uuid.v4() : product.id,
      associatedPetId: product.associatedPetId ?? activePet?.id,
      updatedAt: now,
    );
    try {
      await _repo.upsertProduct(updated);
      if (logScanRecord) {
        await _repo.addScanRecord(
          ScanRecord(
            id: _uuid.v4(),
            productId: updated.id,
            petId: updated.associatedPetId,
            scannedAt: now,
            source: updated.source,
            ocrAvailable: updated.ocrAvailable,
            imagePath: updated.imagePath,
            rawLabelText: updated.rawLabelText,
          ),
        );
      }
      _products = await _repo.getProducts();
      _storageError = null;
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not save food record: $e';
      notifyListeners();
    }
    return updated;
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _repo.deleteProduct(productId);
      _compareIds.remove(productId);
      await _prefs?.setCompareProductIds(_compareIds);
      _products = await _repo.getProducts();
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not delete product: $e';
      notifyListeners();
    }
  }

  Future<void> clearAllHistory() async {
    try {
      await _repo.clearAllProducts();
      _compareIds.clear();
      await _prefs?.setCompareProductIds(_compareIds);
      _products = [];
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not clear history: $e';
      notifyListeners();
    }
  }

  Future<void> clearAllLocalData() async {
    try {
      await _repo.clearAllData();
      _compareIds.clear();
      await _prefs?.setCompareProductIds(_compareIds);
      _pets = [];
      _products = [];
      notifyListeners();
    } catch (e) {
      _storageError = 'Could not delete local data: $e';
      notifyListeners();
    }
  }

  // --- Compare shortlist ---

  bool isInCompare(String productId) => _compareIds.contains(productId);

  /// Returns `true` if updated, `false` if shortlist is full (max 3).
  Future<bool> toggleCompare(String productId) async {
    if (_compareIds.contains(productId)) {
      _compareIds.remove(productId);
    } else {
      if (_compareIds.length >= maxCompareCount) return false;
      _compareIds.add(productId);
    }
    await _prefs?.setCompareProductIds(_compareIds);
    notifyListeners();
    return true;
  }

  Future<void> clearCompare() async {
    _compareIds.clear();
    await _prefs?.setCompareProductIds(_compareIds);
    notifyListeners();
  }

  // --- Settings ---

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    await _prefs?.setCurrencySymbol(symbol);
    notifyListeners();
  }

  String exportJsonSummary() {
    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'app': 'PetFood Scanner',
      'pets': _pets.map((p) => p.toMap()).toList(),
      'products': _products.map((p) => p.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
