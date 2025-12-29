import 'dart:async';
import 'package:flutter/material.dart';

class RentalSearchPage extends StatefulWidget {
  const RentalSearchPage({super.key});

  @override
  State<RentalSearchPage> createState() => _RentalSearchPageState();
}

class _RentalSearchPageState extends State<RentalSearchPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> searchHistory = [];

  //  Local rental data
  final List<Map<String, dynamic>> allRentals = [
    {'name': 'Green Villa', 'location': 'Phnom Penh', 'price': 500},
    {'name': 'Sunrise Apartment', 'location': 'BKK1', 'price': 350},
    {'name': 'River View Condo', 'location': 'Chroy Changvar', 'price': 450},
    {'name': 'City Center Room', 'location': 'Toul Kork', 'price': 300},
    {'name': 'Blue Sky Residence', 'location': 'Sen Sok', 'price': 400},
  ];

  List<Map<String, dynamic>> results = [];
  String searchText = '';
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  //  Local autocomplete search
  void searchRental(String query) {
    if (query.isEmpty) {
      setState(() => results.clear());
      return;
    }

    setState(() {
      results = allRentals.where((rental) {
        final q = query.toLowerCase();
        return rental['name'].toLowerCase().contains(q) ||
            rental['location'].toLowerCase().contains(q);
      }).toList();
    });
  }

  //  Debounce typing
  void onSearchChanged(String value) {
    setState(() => searchText = value);

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      searchRental(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Rentals'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search place name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      searchText = '';
                      results.clear();
                    });
                  },
                )
                    : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          //  Search History (only when empty)
          if (searchText.isEmpty && searchHistory.isNotEmpty)
            Expanded(
              child: ListView(
                children: searchHistory.map((item) {
                  return ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(item),
                    onTap: () {
                      _controller.text = item;
                      onSearchChanged(item);
                    },
                  );
                }).toList(),
              ),
            ),

          // Autocomplete Results
          if (searchText.isNotEmpty)
            Expanded(
              child: results.isEmpty
                  ? const SizedBox()
                  : ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final rental = results[index];
                  return ListTile(
                    leading: const Icon(Icons.place),
                    title: Text(rental['name']),
                    subtitle: Text(rental['location']),
                    onTap: () {
                      _controller.text = rental['name'];

                      if (!searchHistory.contains(rental['name'])) {
                        searchHistory.insert(0, rental['name']);
                      }

                      setState(() {
                        searchText = rental['name'];
                        results.clear(); // hide suggestion list
                      });
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
