import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../provider/medicine_provider.dart';
import '../service/notification_service.dart';
import 'add_medicine_screen.dart';
import 'notification.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Local state to track "taken" medicines for the current session
  final Set<String> _takenMedicines = {};

  @override
  void initState() {
    super.initState();
    // Request permissions when the app starts
    NotificationService().requestPermissions();
  }

  void _toggleTaken(String id) {
    setState(() {
      if (_takenMedicines.contains(id)) {
        _takenMedicines.remove(id);
      } else {
        _takenMedicines.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get current date
    final String todayDate = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          // --- HEADER ---
          _buildHeader(todayDate),

          // --- MEDICINE LIST ---
          Expanded(
            child: Consumer<MedicineProvider>(
              builder: (context, provider, child) {
                if (provider.medicines.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 10, bottom: 80),
                  itemCount: provider.medicines.length,
                  itemBuilder: (context, index) {
                    final medicine = provider.medicines[index];
                    final medKey = medicine.id.toString();
                    final isTaken = _takenMedicines.contains(medKey);

                    final timeOfDay = TimeOfDay(hour: medicine.hour, minute: medicine.minute);
                    final formattedTime = timeOfDay.format(context);

                    return Dismissible(
                      key: Key(medKey),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 25),
                        child: Icon(Icons.delete_outline, color: Colors.red.shade700, size: 30),
                      ),
                      onDismissed: (direction) {
                        provider.removeMedicine(index);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${medicine.name} removed'),
                            behavior: SnackBarBehavior.floating,
                            width: 200,
                          ),
                        );
                      },
                      child: _buildMedicineCard(
                        medicine.name,
                        medicine.dose,
                        formattedTime,
                        isTaken,
                            () => _toggleTaken(medKey),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMedicineScreen()),
          );
        },
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_alarm),
        label: const Text("Add Medicine", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- WIDGET: Header Section (Cleaned) ---
  Widget _buildHeader(String date) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 60, 25, 30),
      decoration: const BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
              IconButton(
                onPressed: () {
                  // Navigate to Notification Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NotificationScreen()),
                  );
                },
                icon: const Icon(Icons.notifications_none,
                    color: Colors.white, size: 28),
              )
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            "Hello,",
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 5),
          const Text(
            "Your Medicines",
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  date,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              // Dynamic Counter
              Consumer<MedicineProvider>(builder: (context, provider, _) {
                int total = provider.medicines.length;
                int taken = _takenMedicines.length;
                int pending = total - taken;
                if (pending < 0) pending = 0;

                return Text(
                  "$pending Pending",
                  style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 16),
                );
              }),
            ],
          )
        ],
      ),
    );
  }

  //Medicine Card
  Widget _buildMedicineCard(String name, String dose, String time, bool isTaken, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isTaken ? Colors.grey.shade100 : Colors.teal.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.medication,
            color: isTaken ? Colors.grey : Colors.teal,
            size: 28,
          ),
        ),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isTaken ? Colors.grey : Colors.black87,
            decoration: isTaken ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.water_drop_outlined, size: 14, color: isTaken ? Colors.grey : Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  dose,
                  style: TextStyle(color: isTaken ? Colors.grey : Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              time,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isTaken ? Colors.grey : Colors.teal,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            InkWell(
              onTap: onTap,
              child: Icon(
                isTaken ? Icons.check_circle : Icons.circle_outlined,
                color: isTaken ? Colors.green : Colors.grey.shade300,
              ),
            )
          ],
        ),
      ),
    );
  }
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_off_outlined, size: 60, color: Colors.teal.shade200),
          ),
          const SizedBox(height: 20),
          Text(
            "No Medicines Today!",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 10),
          Text(
            "Tap + to schedule your first dose.",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}