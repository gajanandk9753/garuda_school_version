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
          color: Colors.white
      ),
      child: child,
    );
  }
}
