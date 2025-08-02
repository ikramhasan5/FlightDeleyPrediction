import 'package:app/Server/api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({Key? key}) : super(key: key);

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  String? year;
  String? quarter;
  String? month;
  String? day;
  String? dayOfWeek;
  String? distance;
  String? cancelled;
  String? diverted;

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final int yearNum = int.parse(year!);
        final int quarterNum = int.parse(quarter!);
        final int monthNum = int.parse(month!);
        final int dayNum = int.parse(day!);
        final int dayOfWeekNum = int.parse(dayOfWeek!);
        final double distanceNum = double.parse(distance!);
        final int cancelledNum = int.parse(cancelled!);
        final int divertedNum = int.parse(diverted!);

        final result = await ApiService.predictFlight(
          year: yearNum,
          quarter: quarterNum,
          month: monthNum,
          day: dayNum,
          dayOfWeek: dayOfWeekNum,
          distance: distanceNum,
          cancelled: cancelledNum,
          diverted: divertedNum,
        );

        if (result != null) {
          // ✅ Save to Firestore
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            await FirebaseFirestore.instance.collection('predictions').add({
              "uid": user.uid,
              "timestamp": Timestamp.now(),
              "Year": yearNum,
              "Quarter": quarterNum,
              "Month": monthNum,
              "DayofMonth": dayNum,
              "DayOfWeek": dayOfWeekNum,
              "Distance": distanceNum,
              "Cancelled": cancelledNum,
              "Diverted": divertedNum,
              "Result": result,
            });
          }

          // 🎯 Show result
          showDialog(
            context: context,
            builder:
                (_) => AlertDialog(
                  title: const Text("Prediction Result"),
                  content: Text("Your flight is: $result"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("OK"),
                    ),
                  ],
                ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to get prediction')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text("Flight Delay Prediction"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                "Year",
                "e.g. 2025",
                Icons.calendar_today,
                (val) => year = val,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Quarter (1–4)",
                ['1', '2', '3', '4'],
                quarter,
                (val) => setState(() => quarter = val),
                Icons.filter_4,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Month (1–12)",
                List.generate(12, (i) => '${i + 1}'),
                month,
                (val) => setState(() => month = val),
                Icons.date_range,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Day of Month",
                List.generate(31, (i) => '${i + 1}'),
                day,
                (val) => setState(() => day = val),
                Icons.today,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Day of Week (1=Mon–7=Sun)",
                ['1', '2', '3', '4', '5', '6', '7'],
                dayOfWeek,
                (val) => setState(() => dayOfWeek = val),
                Icons.calendar_view_day,
              ),
              const SizedBox(height: 20),

              _buildTextField(
                "Distance (km)",
                "e.g. 1200",
                Icons.straighten,
                (val) => distance = val,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Cancelled",
                ['0', '1'],
                cancelled,
                (val) => setState(() => cancelled = val),
                Icons.cancel,
              ),
              const SizedBox(height: 20),

              _buildDropdownField(
                "Diverted",
                ['0', '1'],
                diverted,
                (val) => setState(() => diverted = val),
                Icons.alt_route,
              ),
              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 23, 22, 22),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  label: const Text(
                    "Predict",
                    style: TextStyle(
                      fontSize: 18,
                      color: Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String title,
    List<String> items,
    String? value,
    Function(String?) onChanged,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            items:
                items.map((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              icon: Icon(icon),
              border: InputBorder.none,
            ),
            validator: (val) => val == null ? 'Required field' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    IconData icon,
    Function(String) onSaved,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          validator:
              (val) => val == null || val.isEmpty ? 'Required field' : null,
          onChanged: onSaved,
        ),
      ],
    );
  }
}
