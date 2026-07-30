/// Singleton that holds pharmacist service preferences at runtime.
/// In a real app this would be persisted via shared_preferences / Firestore.
class PharmacistPreferenceStore {
  PharmacistPreferenceStore._();
  static final PharmacistPreferenceStore instance =
      PharmacistPreferenceStore._();

  // ── Profile image ─────────────────────────────────────────────
  String? profileImagePath; // local file path selected by the user

  // ── Profile text fields ───────────────────────────────────────
  String ownerName = '';
  String pharmacyName = '';
  String license = '';
  String location = '';
  String mobile = '';
  bool profileSaved = false; // true after first successful save

  // ── Service preferences ───────────────────────────────────────
  bool onlineDelivery = true;
  bool open247 = false;
  bool onlineCash = true;
}
