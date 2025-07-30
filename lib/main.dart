import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:school_guardian/screens/add_visitor.dart';
import 'package:school_guardian/screens/auth_gate.dart';
import 'package:school_guardian/screens/check_screen.dart';
import 'package:school_guardian/screens/community_guidelines.dart';
import 'package:school_guardian/screens/home_screen.dart';
import 'package:school_guardian/screens/login_screen.dart';
import 'package:school_guardian/screens/profile_screen.dart';
import 'package:school_guardian/screens/scan_id_checkIn.dart';
import 'package:school_guardian/screens/scan_id_checkOut.dart';
import 'package:school_guardian/screens/show_visitors.dart';
import 'package:school_guardian/screens/sign_up.dart';
import 'package:school_guardian/screens/splash_screen.dart';
import 'package:school_guardian/screens/terms_of_use.dart';
import 'package:school_guardian/screens/view_attendance.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School Guardian',
      initialRoute: '/auth_gate',
      routes: {
        '/auth_gate':(context) => AuthGate(),
        '/splash' : (context) => SplashScreen(),
        "/login": (context) => LogIn(),
        "/signup":(context) =>SignUp(),
        "/guidelines":(context) => CommunityGuidelines(),
        "/terms" : (context) => TermsOfUse(),
        "/home" : (context) => HomeScreen(),
        "/view_attendance":(context) => ViewAttendance(),
        "/profile":(context) => ProfileScreen(),
        "/add_visitor": (context) => AddVisitor(),
        "/visitors" : (context) => ShowVisitors(),
        "/check" : (context) => CheckScreen(),
        "/checkIn": (context) => ScanIdCheckin(),
        "/checkOut": (context) => ScanIdCheckout()
      },
    );
  }
}





