import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/panier_provider.dart';
import 'pages/catalogue_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PanierProvider(),
      child: MaterialApp(
        title: 'Ma Boutique',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: CataloguePage(),
      ),
    );
  }
}
