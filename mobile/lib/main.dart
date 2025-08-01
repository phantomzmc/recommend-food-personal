import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'core/di/injection_container.dart';
import 'presentation/bloc/user/user_bloc.dart';
import 'presentation/bloc/food/food_bloc.dart';
import 'presentation/pages/home_page.dart';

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
        BlocProvider<UserBloc>(
          create: (context) => GetIt.instance<UserBloc>(),
        ),
        BlocProvider<FoodBloc>(
          create: (context) => GetIt.instance<FoodBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'Personalized Food',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}