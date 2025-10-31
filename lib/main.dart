import 'package:flutter/material.dart';
import 'package:my_firebase_auth_app/controller/hotel_controller.dart';
import 'package:my_firebase_auth_app/view/google_signin_screen.dart.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => HotelController(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel App',
      home: GoogleSignInScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// class HomePage extends StatefulWidget {
//   final User user;
//   const HomePage({super.key, required this.user});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   static const String apiToken = '71523fdd8d26f585315b4233e39d9263';
//   static const String basePublicUrl = 'https://api.mytravaly.com/public/v1/';

//   final TextEditingController _searchController = TextEditingController();
//   Timer? _debounce;
//   bool isLoading = true;
//   String? error;
//   List<Hotel> hotels = [];
//   String? visitorToken;

//   // 🔹 PAGINATION VARIABLES
//   final ScrollController _scrollController = ScrollController();
//   int _page = 1;
//   bool _hasMore = true;
//   bool _isLoadingMore = false;
//   final int _limit = 10;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAllHotels();
//     _scrollController.addListener(_scrollListener); // 🔹 Pagination listener
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _debounce?.cancel();
//     _scrollController.dispose(); // 🔹 dispose scroll controller
//     super.dispose();
//   }

//   void _scrollListener() {
//     if (_scrollController.position.pixels >=
//             _scrollController.position.maxScrollExtent - 200 &&
//         !_isLoadingMore &&
//         _hasMore) {
//       _loadMoreHotels();
//     }
//   }

//   // ✅ Step 1: Get visitor token
//   Future<String> _getVisitorToken() async {
//     if (visitorToken != null && visitorToken!.isNotEmpty) return visitorToken!;

//     try {
//       final response = await http.post(
//         Uri.parse(basePublicUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'authtoken': apiToken,
//         },
//         body: jsonEncode({
//           "action": "deviceRegister",
//           "deviceRegister": {
//             "deviceModel": "RMX3521",
//             "deviceFingerprint":
//                 "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001/S.f1bb32-7f7fa_1:user/release-keys",
//             "deviceBrand": "realme",
//             "deviceId": "RE54E2L1",
//             "deviceName": "RMX3521_11_C.10",
//             "deviceManufacturer": "realme",
//             "deviceProduct": "RMX3521",
//             "deviceSerialNumber": "unknown"
//           }
//         }),
//       );

//       print('DEVICE REGISTER STATUS: ${response.statusCode}');
//       print('DEVICE REGISTER BODY: ${response.body}');

//       if (response.statusCode != 200 && response.statusCode != 201) {
//         throw Exception('Failed to register device');
//       }

//       final data = json.decode(utf8.decode(response.bodyBytes));
//       final token = data['data']?['visitorToken']?.toString();
//       if (token == null || token.isEmpty) {
//         throw Exception('visitorToken missing in API response');
//       }

//       visitorToken = token;
//       return token;
//     } catch (e) {
//       print('Error getting visitor token: $e');
//       rethrow;
//     }
//   }

//   // ✅ Step 2: Fetch hotels (first page)
//   Future<void> _fetchAllHotels() async {
//     setState(() {
//       isLoading = true;
//       error = null;
//       _page = 1; // 🔹 reset to first page
//       _hasMore = true;
//     });

//     try {
//       final token = await _getVisitorToken();

//       final response = await http.post(
//         Uri.parse(basePublicUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'authtoken': apiToken,
//           'visitortoken': token,
//         },
//         body: jsonEncode({
//           "action": "popularStay",
//           "popularStay": {
//             "limit": _limit,
//             "page": _page, // 🔹 add pagination page param
//             "entityType": "Any",
//             "filter": {
//               "searchType": "byCity",
//               "searchTypeInfo": {
//                 "country": "India",
//                 "state": "Jharkhand",
//                 "city": "Jamshedpur"
//               }
//             },
//             "currency": "INR"
//           }
//         }),
//       );

//       print('HOTEL STATUS: ${response.statusCode}');
//       print('HOTEL BODY: ${response.body}');

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = json.decode(utf8.decode(response.bodyBytes));
//         List<dynamic>? hotelsList = data['data'];

//         if (hotelsList != null && hotelsList.isNotEmpty) {
//           setState(() {
//             hotels = hotelsList.map((e) => Hotel.fromJson(e)).toList();
//             _hasMore = hotelsList.length == _limit;
//           });
//         } else {
//           setState(() {
//             hotels = [];
//             _hasMore = false;
//           });
//         }
//       } else {
//         throw Exception('Failed to load hotels');
//       }
//     } catch (e) {
//       setState(() {
//         error = e.toString();
//         hotels = [];
//       });
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   // 🔹 PAGINATION - load more
//   Future<void> _loadMoreHotels() async {
//     if (!_hasMore || _isLoadingMore) return;
//     setState(() => _isLoadingMore = true);

//     try {
//       final token = await _getVisitorToken();
//       _page++;

//       final response = await http.post(
//         Uri.parse(basePublicUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'authtoken': apiToken,
//           'visitortoken': token,
//         },
//         body: jsonEncode({
//           "action": "popularStay",
//           "popularStay": {
//             "limit": _limit,
//             "page": _page,
//             "entityType": "Any",
//             "filter": {
//               "searchType": "byCity",
//               "searchTypeInfo": {
//                 "country": "India",
//                 "state": "Jharkhand",
//                 "city": "Jamshedpur"
//               }
//             },
//             "currency": "INR"
//           }
//         }),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = json.decode(utf8.decode(response.bodyBytes));
//         List<dynamic>? hotelsList = data['data'];

//         if (hotelsList != null && hotelsList.isNotEmpty) {
//           setState(() {
//             hotels.addAll(hotelsList.map((e) => Hotel.fromJson(e)));
//             _hasMore = hotelsList.length == _limit;
//           });
//         } else {
//           setState(() => _hasMore = false);
//         }
//       } else {
//         setState(() => _hasMore = false);
//       }
//     } catch (e) {
//       print('Pagination error: $e');
//     } finally {
//       setState(() => _isLoadingMore = false);
//     }
//   }

//   // ✅ Search
//   Future<void> _searchHotels(String query) async {
//     if (query.isEmpty) {
//       _fetchAllHotels();
//       return;
//     }

//     setState(() {
//       isLoading = true;
//       error = null;
//       _page = 1;
//     });

//     try {
//       final token = await _getVisitorToken();
//       final response = await http.post(
//         Uri.parse(basePublicUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'authtoken': apiToken,
//           'visitortoken': token,
//         },
//         body: jsonEncode({
//           "action": "searchStay",
//           "searchStay": {
//             "filter": {
//               "searchType": "byCity",
//               "searchTypeInfo": {"country": "India", "state": "", "city": query}
//             },
//             "currency": "INR"
//           }
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(utf8.decode(response.bodyBytes));
//         final listData = (data['searchStayResult'] ??
//             data['popularStayResult'] ??
//             data['PropertyList'] ??
//             []) as List;
//         setState(() {
//           hotels = listData.map((e) => Hotel.fromJson(e)).toList();
//         });
//       } else {
//         throw Exception('Failed to search hotels');
//       }
//     } catch (e) {
//       setState(() {
//         error = e.toString();
//         hotels = [];
//       });
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   void _onSearchChanged() {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 600), () {
//       final query = _searchController.text.trim();
//       _searchHotels(query);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Hotels')),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Align(
//               alignment: Alignment.centerLeft,
//               child: Text('Welcome, ${widget.user.name}',
//                   style: const TextStyle(fontSize: 16)),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: TextField(
//               controller: _searchController,
//               decoration: const InputDecoration(
//                 hintText: 'Search hotels by city (e.g., Delhi)',
//                 prefixIcon: Icon(Icons.search),
//                 border: OutlineInputBorder(),
//               ),
//               onChanged: (_) => _onSearchChanged(),
//             ),
//           ),
//           Expanded(
//             child: Builder(
//               builder: (context) {
//                 if (isLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (error != null) {
//                   return Center(
//                     child: Text('Error: $error',
//                         style: TextStyle(color: Colors.red)),
//                   );
//                 } else if (hotels.isEmpty) {
//                   return const Center(child: Text('No hotels found'));
//                 } else {
//                   return RefreshIndicator(
//                     onRefresh: _fetchAllHotels,
//                     child: ListView.builder(
//                       controller: _scrollController, // 🔹 pagination controller
//                       itemCount: hotels.length + (_isLoadingMore ? 1 : 0),
//                       itemBuilder: (context, index) {
//                         if (index == hotels.length) {
//                           return const Padding(
//                             padding: EdgeInsets.all(16),
//                             child: Center(child: CircularProgressIndicator()),
//                           );
//                         }

//                         final hotel = hotels[index];
//                         final location = [hotel.address]
//                             .where((e) => e.isNotEmpty)
//                             .join(', ');

//                         return Card(
//                           margin: const EdgeInsets.symmetric(
//                               horizontal: 8, vertical: 6),
//                           elevation: 3,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: ListTile(
//                             leading: ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: hotel.propertyImage.isNotEmpty
//                                   ? Image.network(
//                                       hotel.propertyImage,
//                                       width: 70,
//                                       height: 70,
//                                       fit: BoxFit.cover,
//                                     )
//                                   : const Icon(Icons.hotel, size: 50),
//                             ),
//                             title: Text(
//                               hotel.propertyName,
//                               style: const TextStyle(
//                                   fontWeight: FontWeight.bold, fontSize: 16),
//                             ),
//                             subtitle: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const SizedBox(height: 4),
//                                 Text(location,
//                                     style: const TextStyle(fontSize: 13)),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     Icon(Icons.star,
//                                         color: Colors.amber.shade600, size: 16),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       '${hotel.rating?.toStringAsFixed(1) ?? 'N/A'} ★',
//                                       style: const TextStyle(fontSize: 13),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             trailing: Text(
//                               hotel.price,
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.green,
//                                 fontSize: 15,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ✅ Hotel model
// class Hotel {
//   final String propertyName;
//   final int propertyStar;
//   final String propertyImage;
//   final String propertyType;
//   final double? rating;
//   final String address;
//   final String price;
//   final String propertyUrl;

//   Hotel({
//     required this.propertyName,
//     required this.propertyStar,
//     required this.propertyImage,
//     required this.propertyType,
//     required this.rating,
//     required this.address,
//     required this.price,
//     required this.propertyUrl,
//   });

//   factory Hotel.fromJson(Map<String, dynamic> json) {
//     return Hotel(
//       propertyName: json['propertyName'] ?? '',
//       propertyStar: json['propertyStar'] ?? 0,
//       propertyImage: json['propertyImage'] ?? '',
//       propertyType: json['propertyType'] ?? '',
//       rating: (json['googleReview']?['data']?['overallRating'] ?? 0).toDouble(),
//       address: json['propertyAddress']?['street'] ?? '',
//       price: json['staticPrice']?['displayAmount'] ?? '',
//       propertyUrl: json['propertyUrl'] ?? '',
//     );
//   }
// }

// class User {
//   final String name;
//   User({required this.name});
// }
