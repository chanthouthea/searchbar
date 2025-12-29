import 'package:flutter/material.dart';
import 'rental_search_page.dart'; // Import the rental search page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rental Search App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const RentalSearchPage(), // Launch the rental search page
    );
  }
}
