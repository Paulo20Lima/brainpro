import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/brain_pro_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final provider = BrainProProvider();
  await provider.init(); // inicializa Hive e carrega os dados

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider.value(value: provider)],
      child: const BrainProApp(),
    ),
  );
}

class BrainProApp extends StatelessWidget {
  const BrainProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrainPro',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,

      theme: ThemeData.light(),

      darkTheme: ThemeData(
        useMaterial3: true,

        colorScheme: const ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.purpleAccent,
          surface: Color(0xFF1C1C1E),
        ),

        scaffoldBackgroundColor: const Color(0xFF0F0F0F),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F0F0F),
          elevation: 0,
          centerTitle: true,
        ),

        cardTheme: CardThemeData(
          color: const Color(0xFF1C1C1E),
          elevation: 4,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),

        textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.white)),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurpleAccent,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.deepPurpleAccent,
        ),
      ),

      home: const HomeScreen(),
    );
  }
}
