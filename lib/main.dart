import 'package:aut_cse464_class_project/firebase_options.dart';
import 'package:aut_cse464_class_project/provider/counter_provider.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/main_app_home.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async{

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
);

  runApp(const IUBApp());
}

class IUBApp extends StatelessWidget {
  const IUBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => StudentManagementProvider()),
        ChangeNotifierProvider(create: (context) => CounterProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
          primaryColor: Colors.pink,
        ),
        home: MainAppHome(),
      ),
    );
  }
}



