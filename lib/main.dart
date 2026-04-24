import 'package:flutter/material.dart';
import 'package:librova/config/app_theme.dart';
import 'package:librova/config/supabase_config.dart';
import 'package:librova/screens/auth/welcome_screen.dart';
import 'package:librova/screens/home/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  
  // ✅ Pastikan user sudah login
  final user = Supabase.instance.client.auth.currentUser;
  print('Current user: ${user?.email}'); // Debug
  
  runApp(const LibrovaApp());
}

class LibrovaApp extends StatelessWidget {
  const LibrovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = Supabase.instance.client.auth.currentUser;
        
        return MaterialApp(
          title: 'Librova',
          theme: AppTheme.lightTheme,
          home: user != null ? const HomeScreen() : const WelcomeScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}