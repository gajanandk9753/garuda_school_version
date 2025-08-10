import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_guardian/custom/custom_container.dart';

class CheckScreen extends StatelessWidget {
  const CheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        body: CustomBgContainer(
          child: Column(
            children: [
              _buildAppBar(screenWidth),
              Spacer(),
              _buildCheckButtons(screenWidth,context),
              Spacer()
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(double screenWidth) {
    return Container(
      width: screenWidth,
      height: 80,
      decoration: const BoxDecoration(
        color: Color(0xFF0C3C60),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage("lib/assets/Garuda_logo.png"),
                  fit: BoxFit.contain,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCheckButtons(double screenWidth,BuildContext context){
    return Column(
      children: [
        Container(
      width: screenWidth * 0.6,
      margin: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: (){
          Navigator.pushNamed(context, "/checkIn");
        },
        child: Text(
          "Check In",
          style: GoogleFonts.robotoCondensed(
            fontSize: 24,
            color: Colors.green,
          ),
        ),
      ),
    ),
        SizedBox(height: 100,),
        Container(
          margin: EdgeInsets.all(40),
          width: screenWidth * 0.6,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextButton(
            onPressed: (){
              Navigator.pushNamed(context, "/checkOut");
            },
            child: Text(
              "Check Out",
              style: GoogleFonts.robotoCondensed(
                fontSize: 24,
                color: Colors.red,
              ),
            ),
          ),
        )
      ],
    );
  }

}
