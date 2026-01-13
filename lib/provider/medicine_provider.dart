import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';
import '../service/notification_service.dart';

class MedicineProvider with ChangeNotifier {
  List<Medicine> _medicines = [];

  List<Medicine> get medicines => _medicines;

  MedicineProvider() {
    _loadMedicines();
  }

  // Load from SharedPreferences
  Future<void> _loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedList = prefs.getStringList('medicines');

    if (storedList != null) {
      // Decode the JSON string back to Medicine objects
      _medicines = storedList.map((item) => Medicine.fromJson(item)).toList();
      _sortMedicines();
      notifyListeners();
    }
  }

  // Add Medicine
  // UPDATE: Removed redundant 'int minute' param, just use TimeOfDay
  Future<void> addMedicine(String name, String dose, TimeOfDay time) async {
    final newMedicine = Medicine(
      id: DateTime.now().toString(), // Generates a unique string ID based on time
      name: name,
      dose: dose,
      hour: time.hour,
      minute: time.minute,
    );

    _medicines.add(newMedicine);
    _sortMedicines();

    // 1. Save to Storage
    _saveToPrefs();

    // 2. Schedule Notification
    // We use id.hashCode to convert the String ID to the Int ID required by the plugin
    await NotificationService().scheduleNotification(
      id: newMedicine.id.hashCode,
      title: "Medicine Time!",
      body: "Take $dose of $name",
      scheduledTime: time, // Pass the TimeOfDay object directly if your service supports it, or pass hour/min
    );

    notifyListeners();
  }

  // Remove Medicine (NEW)
  Future<void> removeMedicine(int index) async {
    // 1. Get the medicine before removing it so we can get its ID
    final medicineToRemove = _medicines[index];

    // 2. Cancel the Notification
    await NotificationService().cancelNotification(medicineToRemove.id.hashCode);

    // 3. Remove from list
    _medicines.removeAt(index);

    // 4. Update Storage and UI
    _saveToPrefs();
    notifyListeners();
  }

  // Sort Logic (Earliest time first)
  void _sortMedicines() {
    _medicines.sort((a, b) {
      if (a.hour != b.hour) {
        return a.hour.compareTo(b.hour);
      }
      return a.minute.compareTo(b.minute);
    });
  }

  // Save List to SharedPreferences
  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // Encode the Medicine objects to JSON strings
    final List<String> stringList = _medicines.map((item) => item.toJson()).toList();
    await prefs.setStringList('medicines', stringList);
  }
}