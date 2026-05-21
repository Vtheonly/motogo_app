import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/location_provider.dart';
import 'screens/splash_screen.dart';

// Global flag to track if Firebase is safely initialized
bool isFirebaseAvailable = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    isFirebaseAvailable = true;
    debugPrint('Firebase initialized successfully.');
  } catch (e) {
    isFirebaseAvailable = false;
    debugPrint('Firebase initialization failed. Running in offline/demo mode.');
    debugPrint('Error details: $e');
  }

  runApp(const MotoGoApp());
}

class MotoGoApp extends StatelessWidget {
  const MotoGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MotoGo',
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        builder: (context, child) {
          return Container(
            color: const Color(0xFF1E1E2C), // Premium slate/dark background for wide layouts
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 450;
                  return Container(
                    decoration: isWide
                        ? BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 40,
                                spreadRadius: 5,
                              )
                            ],
                            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                          )
                        : null,
                    child: ClipRRect(
                      borderRadius: isWide ? BorderRadius.circular(24) : BorderRadius.zero,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 450),
                        child: child!,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
