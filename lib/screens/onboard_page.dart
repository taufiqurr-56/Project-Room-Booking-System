import 'package:flutter/material.dart';

import 'package:room_booking_project/constants.dart';
import 'package:room_booking_project/screens/logPage.dart';
import 'package:room_booking_project/screens/regPage.dart';

class onBoardPage extends StatefulWidget {
  const new({super.key});

  @override
  State<onBoardPage> createState() => _onBoardPageState();
}

class _onBoardPageState extends State<onBoardPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      body: ListView(
        padding: EdgeInsets.all(30),
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 35),
              Image.asset(
                "assets/images/logo_UB.jpg",
                height: 300,
                width: 300,
                fit: BoxFit.cover,
              ),

              SizedBox(height: 60),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  "Book Your Classroom Easily",
                  style: h1,
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  //button
                  SizedBox(
                    height: 60,
                    width: 160,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: maroon,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => logInPage()),
                        );
                      },
                      child: Text(
                        "Login",
                        style: h2.copyWith(color: white, fontSize: 20),
                      ),
                    ),
                  ),

                  SizedBox(width: 20),

                  SizedBox(
                    height: 60,
                    width: 160,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: eggShell,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => registPage()),
                        );
                      },
                      child: Text(
                        "Register",
                        style: h2.copyWith(color: black, fontSize: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
