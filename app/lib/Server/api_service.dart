import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<String?> predictFlight({
    required int year,
    required int quarter,
    required int month,
    required int day,
    required int dayOfWeek,
    required double distance,
    required int cancelled,
    required int diverted,
  }) async {
    final body = jsonEncode({
      "Year": year,
      "Quarter": quarter,
      "Month": month,
      "DayofMonth": day,
      "DayOfWeek": dayOfWeek,
      "Distance": distance,
      "Cancelled": cancelled,
      "Diverted": diverted,
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status']; // "Delayed" or "Not Delayed"
      } else {
        print('Backend error: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception: $e');
      return null;
    }
  }
}
