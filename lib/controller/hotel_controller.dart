// lib/controller/hotel_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_firebase_auth_app/models/homepage.dart';

class HotelController with ChangeNotifier {
  static const String apiToken = '71523fdd8d26f585315b4233e39d9263';
  static const String basePublicUrl = 'https://api.mytravaly.com/public/v1/';
  String? visitorToken;
  List<Hotel> hotels = [];

  // pagination
  int page = 1;
  bool hasNextPage = true;
  bool isLoading = false;

  /// Get visitor token (cached)
  Future<String> getVisitorToken() async {
    if (visitorToken != null && visitorToken!.isNotEmpty) return visitorToken!;
    final response = await http.post(
      Uri.parse(basePublicUrl),
      headers: {
        'Content-Type': 'application/json',
        'authtoken': apiToken,
      },
      body: jsonEncode({
        "action": "deviceRegister",
        "deviceRegister": {
          "deviceModel": "RMX3521",
          "deviceFingerprint":
              "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001/S.f1bb32-7f7fa_1:user/release-keys",
          "deviceBrand": "realme",
          "deviceId": "RE54E2L1",
          "deviceName": "RMX3521_11_C.10",
          "deviceManufacturer": "realme",
          "deviceProduct": "RMX3521",
          "deviceSerialNumber": "unknown"
        }
      }),
    );

    final data = json.decode(utf8.decode(response.bodyBytes));
    visitorToken = data['data']?['visitorToken']?.toString() ?? '';
    return visitorToken!;
  }

  /// Fetch hotels with pagination
  Future<void> fetchHotels({int limit = 10, int page = 1}) async {
    if (isLoading) return; // avoid multiple parallel calls
    isLoading = true;
    notifyListeners();

    try {
      final token = await getVisitorToken();
      final response = await http.post(
        Uri.parse(basePublicUrl),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': apiToken,
          'visitortoken': token,
        },
        body: jsonEncode({
          "action": "popularStay",
          "popularStay": {
            "limit": limit,
            "page": page,
            "entityType": "Any",
            "filter": {
              "searchType": "byCountry",
              "searchTypeInfo": {
                "country": "India",
                // "state": "Jharkhand",
                // "city": "Jamshedpur"
              }
            },
            "currency": "INR"
          }
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> results = data['data'] ?? [];

        if (page == 1) {
          hotels = results.map((e) => Hotel.fromJson(e)).toList();
        } else {
          hotels.addAll(results.map((e) => Hotel.fromJson(e)).toList());
        }

        hasNextPage = results.length == limit;
        this.page = page;
      } else {
        throw Exception('Failed to load hotels');
      }
    } catch (e) {
      debugPrint('Error fetching hotels: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Search hotels
  Future<void> searchHotels(String query) async {
    if (query.isEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      final token = await getVisitorToken();

      final response = await http.post(
        Uri.parse(basePublicUrl),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': apiToken,
          'visitortoken': token,
        },
        body: jsonEncode({
          "action": "searchAutoComplete",
          "searchAutoComplete": {
            "inputText": query,
            "searchType": [
              "byCity",
              "byState",
              "byCountry",
              "byRandom",
              "byPropertyName"
            ],
            "limit": 10
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        if (data['status'] == true &&
            data['data'] != null &&
            data['data']['autoCompleteList'] != null) {
          final autoData = data['data']['autoCompleteList'];

          List<dynamic> allResults = [];

          for (var key in autoData.keys) {
            if (autoData[key]['present'] == true &&
                autoData[key]['listOfResult'] is List) {
              allResults.addAll(autoData[key]['listOfResult']);
            }
          }

          hotels = allResults.map((e) {
            final address = e['address'] ?? {};
            return Hotel(
              propertyName:
                  e['valueToDisplay'] ?? e['propertyName'] ?? 'Unknown',
              propertyStar: 0,
              propertyImage: '',
              propertyType: '',
              rating: 0.0,
              address: address['street'] ?? '',
              city: address['city'] ?? '',
              state: address['state'] ?? '',
              country: address['country'] ?? '',
              price: '',
              propertyUrl: '',
              freeWifi: false,
              freeCancellation: false,
              payAtHotel: false,
              payNow: false,
            );
          }).toList();

          debugPrint("✅ Loaded ${hotels.length} auto-complete results");
        } else {
          hotels = [];
          debugPrint("⚠️ No results found for '$query'");
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error searching hotels: $e');
      hotels = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
