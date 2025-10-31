import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:my_firebase_auth_app/controller/hotel_controller.dart';
import 'package:my_firebase_auth_app/models/user_model.dart';
import 'package:my_firebase_auth_app/view/google_signin_screen.dart.dart';

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HotelController _hotelController = HotelController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool isLoading = false;
  String? error;
  String? visitorToken;

  @override
  void initState() {
    super.initState();
    _hotelController.fetchHotels(page: _hotelController.page);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  /// 🔹 Pagination buttons UI
  Widget _buildPaginationControls(
      BuildContext context, HotelController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: controller.page > 1 && !controller.isLoading
                ? () => controller.fetchHotels(page: controller.page - 1)
                : null,
            icon: const Icon(Icons.arrow_back),
            label: const Text("Previous"),
          ),
          const SizedBox(width: 16),
          Text("Page ${controller.page}", style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: controller.hasNextPage && !controller.isLoading
                ? () => controller.fetchHotels(page: controller.page + 1)
                : null,
            icon: const Icon(Icons.arrow_forward),
            label: const Text("Next"),
          ),
        ],
      ),
    );
  }

  /// 🔹 Debounced search to prevent API spam
  void _onSearchChanged(String query, HotelController controller) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (query.isNotEmpty) {
        controller.searchHotels(query);
      } else {
        controller.fetchHotels(page: 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HotelController>.value(
      value: _hotelController,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent,
          title: Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundImage:
                    NetworkImage('https://www.gravatar.com/avatar/?d=mp'),
              ),
              const SizedBox(width: 10),
              Text(
                'Demo User',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => GoogleSignInScreen()),
                );
              },
            ),
          ],
        ),
        body: Consumer<HotelController>(
          builder: (context, controller, child) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Welcome, ${widget.user.displayName}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search hotels by city (e.g., Delhi)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (query) => _onSearchChanged(query, controller),
                  ),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (controller.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (controller.hotels.isEmpty) {
                        return const Center(child: Text('No hotels found'));
                      } else {
                        return RefreshIndicator(
                          onRefresh: () => controller.fetchHotels(page: 1),
                          child: ListView.builder(
                            itemCount: controller.hotels.length +
                                1, // +1 for pagination
                            itemBuilder: (context, index) {
                              if (index == controller.hotels.length) {
                                return _buildPaginationControls(
                                    context, controller);
                              }

                              final hotel = controller.hotels[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  leading: SizedBox(
                                    width: 70,
                                    height: 70,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: hotel.propertyImage.isNotEmpty
                                          ? Image.network(
                                              hotel.propertyImage,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  const Icon(Icons.broken_image,
                                                      size: 40),
                                            )
                                          : const Icon(Icons.hotel, size: 40),
                                    ),
                                  ),
                                  title: Text(
                                    hotel.propertyName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(hotel.city,
                                          style: const TextStyle(fontSize: 13)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.star,
                                              color: Colors.amber.shade600,
                                              size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${hotel.rating.toStringAsFixed(1)} ★',
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: Text(
                                    hotel.price,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
