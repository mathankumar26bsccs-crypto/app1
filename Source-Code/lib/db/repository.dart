import '../models/pet_food_product.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';

abstract class AppRepository {
  Future<List<PetProfile>> getPets();
  Future<void> upsertPet(PetProfile pet);
  Future<void> setActivePet(String petId);
  Future<void> deletePet(String petId);

  Future<List<PetFoodProduct>> getProducts();
  Future<void> upsertProduct(PetFoodProduct product);
  Future<void> deleteProduct(String productId);
  Future<void> clearAllProducts();

  Future<List<ScanRecord>> getScanRecords({String? productId});
  Future<void> addScanRecord(ScanRecord record);

  Future<void> clearAllData();
}
