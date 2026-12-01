import 'package:flutter/material.dart';
import 'package:room_booking_project/constants.dart';
import 'package:room_booking_project/screens/infoPage.dart';

class dashboard extends StatefulWidget {
  const new({super.key});

  @override
  State<dashboard> createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        automaticallyImplyLeading: false,

        leading: IconButton(
          onPressed: () {},
          icon: Icon(Icons.menu),
          color: white,
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => accInfo()),
              );
            },
            icon: Icon(Icons.person),
            color: white,
          ),
        ],
      ),

      body: ListView(
        padding: EdgeInsets.all(50),
        children: [
          Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Text("Halo, user!", style: h1),
              ),

              SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: white,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(""),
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
