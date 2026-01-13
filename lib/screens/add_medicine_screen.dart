import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/medicine_provider.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  TimeOfDay? _selectedTime;

  // New: Track selected medicine type
  int _selectedTypeIndex = 0;
  final List<Map<String, dynamic>> _medTypes = [
    {'icon': Icons.medication, 'label': 'Pill'},
    {'icon': Icons.local_drink, 'label': 'Syrup'},
    {'icon': Icons.vaccines, 'label': 'Shot'},
    {'icon': Icons.healing, 'label': 'Other'},
  ];

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal,
              onPrimary: Colors.white,
              onSurface: Colors.teal,
            ),
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveMedicine() {
    if (_formKey.currentState!.validate()) {
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please set a reminder time ⏰'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Optional: You could append the type to the name if you want to save it
      // String finalName = "${_nameController.text} (${_medTypes[_selectedTypeIndex]['label']})";

      Provider.of<MedicineProvider>(context, listen: false).addMedicine(
        _nameController.text,
        _doseController.text,
        _selectedTime!,
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Dismiss keyboard when tapping outside
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text("New Reminder"),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.teal,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text("Medicine Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_medTypes.length, (index) {
                      return _buildTypeSelector(index);
                    }),
                  ),
                  const SizedBox(height: 30),
                  _buildLabel("Medicine Name"),
                  Container(
                    decoration: _fieldDecoration(),
                    child: TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration("Ex: Paracetamol", Icons.medical_services_outlined),
                      validator: (value) => value!.isEmpty ? 'What is the medicine name?' : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildLabel("Dosage"),
                  Container(
                    decoration: _fieldDecoration(),
                    child: TextFormField(
                      controller: _doseController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration("Ex: 500mg, 1 tablet", Icons.scale_outlined),
                      validator: (value) => value!.isEmpty ? 'How much should you take?' : null,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildLabel("Reminder Time"),
                  InkWell(
                    onTap: _pickTime,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _selectedTime != null ? Colors.teal : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5)),
                        ],
                        border: _selectedTime == null ? Border.all(color: Colors.grey.shade300) : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.alarm,
                            color: _selectedTime != null ? Colors.white : Colors.teal,
                            size: 28,
                          ),
                          const SizedBox(width: 15),
                          Text(
                            _selectedTime == null ? "Select Time" : _selectedTime!.format(context),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: _selectedTime != null ? Colors.white : Colors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 5. Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveMedicine,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                        shadowColor: Colors.orange.withOpacity(0.4),
                      ),
                      child: const Text(
                        "Confirm Schedule",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 5),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
      ),
    );
  }

  Widget _buildTypeSelector(int index) {
    bool isSelected = _selectedTypeIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTypeIndex = index),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isSelected ? Colors.teal : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.grey.shade200, blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(
              _medTypes[index]['icon'],
              color: isSelected ? Colors.white : Colors.grey,
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _medTypes[index]['label'],
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.teal : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _fieldDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5)),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.teal),
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: TextStyle(color: Colors.grey.shade400),
    );
  }
}