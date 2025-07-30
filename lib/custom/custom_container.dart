import 'package:flutter/material.dart';

class CustomBgContainer extends StatelessWidget {
  final Widget child;
  CustomBgContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF135A95),
              Color(0xFF0C3C60),
              Color(0xFF336E9A)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
      ),
      child: child,
    );
  }
}
