import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:school_guardian/screens/categories/categories_screen.dart';
import 'package:school_guardian/screens/checkOut_visitors.dart';
import 'package:school_guardian/screens/others/add_visitor.dart';
import 'package:school_guardian/screens/others/auth_gate.dart';
import 'package:school_guardian/screens/others/check_screen.dart';
import 'package:school_guardian/screens/others/community_guidelines.dart';
import 'package:school_guardian/screens/view_password/create_view_password.dart';
import 'package:school_guardian/screens/view_password/enter_view_password.dart';
import 'package:school_guardian/screens/home_screen.dart';
import 'package:school_guardian/screens/log_sign_in/login_screen.dart';
import 'package:school_guardian/screens/others/profile_screen.dart';
import 'package:school_guardian/screens/scan_id/scan_id_checkIn.dart';
import 'package:school_guardian/screens/scan_id/scan_id_checkOut.dart';
import 'package:school_guardian/screens/others/show_visitors.dart';
import 'package:school_guardian/screens/log_sign_in/sign_up.dart';
import 'package:school_guardian/screens/others/splash_screen.dart';
import 'package:school_guardian/screens/others/terms_of_use.dart';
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
        "/signup":(context) => SignUp(),
        "/guidelines":(context) => CommunityGuidelines(),
        "/terms" : (context) => TermsOfUse(),
        "/home" : (context) => HomeScreen(),
        "/view_attendance":(context) => ViewAttendance(),
        "/profile":(context) => ProfileScreen(),
        "/add_visitor": (context) => AddVisitor(), // not in use
        "/visitors" : (context) => ShowVisitors(),
        "/checkOutVisitors": (context) => CheckOutVisitors(),
        "/check" : (context) => CheckScreen(), // hatega
        "/checkIn": (context) => ScanIdCheckin(),
        "/checkOut": (context) => ScanIdCheckout(),
        "/create_password": (context) => CreateViewPassword(),
        "/enter_password": (context) => EnterViewPassword(),
        "/categories":(context) => CategoriesScreen(),
      },
    );
  }
}





