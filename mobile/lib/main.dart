import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'presentation/bloc/food/food_bloc.dart';
import 'presentation/bloc/user/user_bloc.dart';
import 'presentation/bloc/user/user_event.dart';
import 'presentation/pages/auth/auth_page.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/profile_setup_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<UserBloc>()..add(CheckAuthStatus()),
        ),
        BlocProvider(
          create: (context) => sl<FoodBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Personalized Food App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/home': (context) => const HomePage(),
          '/profile-setup': (context) => const ProfileSetupPage(),
        },
      ),
    );
  }
}
