import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'src/search_controller.dart';
import 'src/search_repository.dart';
import 'src/search_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SearchStateController(SearchRepository()),
      child: const TravelaApp(),
    ),
  );
}

class TravelaApp extends StatelessWidget {
  const TravelaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Travela',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0b6e69)),
          useMaterial3: true,
        ),
        home: const SearchScreen(),
      );
}
