

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CircularProgressWithText extends StatelessWidget {
  final double progress; // 0 to 100
  final String label;
  final String valueText;
  final Color progressColorStart;
  final Color progressColorEnd;

  const CircularProgressWithText({
    Key? key,
    required this.progress,
    required this.label,
    required this.valueText,
    this.progressColorStart = const Color(0xFF6A11CB),
    this.progressColorEnd = const Color(0xFF2575FC),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress / 100,
                strokeWidth: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progressColorStart,
                ),
              ),
              Text(
                valueText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }
}


String formatForSapB1(String dateStr) {
  if (dateStr.isEmpty || dateStr == "Select Date") return "";

  try {
    // If the input is already in 'yyyy-MM-dd', return it directly
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateStr)) {
      return dateStr;
    }

    // Try parsing common display formats (e.g., "10 Aug 2026")
    DateTime parsedDate = DateFormat('d MMM yyyy').parse(dateStr);
    return DateFormat('yyyy-MM-dd').format(parsedDate);
  } catch (e) {
    try {
      // Fallback: Try general DateTime parse if it's an ISO string or standard format
      DateTime parsedDate = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd').format(parsedDate);
    } catch (_) {
      // Return empty or original string if parsing completely fails
      return "";
    }
  }
}
