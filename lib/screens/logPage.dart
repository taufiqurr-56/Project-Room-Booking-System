import 'package:flutter/material.dart';
import 'package:room_booking_project/constants.dart';
import 'package:room_booking_project/screens/homePage.dart';
import 'package:room_booking_project/screens/regPage.dart';

class logInPage extends StatefulWidget {
  const new({super.key});

  @override
  State<logInPage> createState() => _logInPageState();
}

class _logInPageState extends State<logInPage> {
  bool hidden = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(backgroundColor: maroon, automaticallyImplyLeading: false),

      body: ListView(
        padding: EdgeInsets.all(30),
        children: [
          Column(
            children: [
              SizedBox(height: 50),
              Text("Login here", style: h1.copyWith(fontSize: 50)),
              SizedBox(height: 10),
              Text(
                "Wellcome back",
                style: h2.copyWith(
                  fontSize: 20,
                  color: black,
                  fontWeight: .normal,
                ),
              ),

              SizedBox(height: 70),
              TextField(
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 20,
                  ),
                  fillColor: lightorange,
                  filled: true,
                  hintText: "Email/User name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.email),
                ),
              ),

              SizedBox(height: 20),
              TextField(
                obscureText: hidden,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 20,
                  ),
                  fillColor: lightorange,
                  filled: true,
                  hintText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        hidden = !hidden;
                      });
                    },
                    icon: Icon(
                      hidden ? Icons.remove_red_eye : Icons.visibility_off,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 25),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => registPage()),
                    );
                  },
                  child: Text(
                    "Forgot your password?",
                    style: h2.copyWith(fontSize: 15, fontWeight: .normal),
                  ),
                ),
              ),

              SizedBox(height: 40),
              SizedBox(
                height: 60,
                width: double.infinity,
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
                      MaterialPageRoute(builder: (context) => dashboard()),
                    );
                  },
                  child: Text(
                    "Sign In",
                    style: h2.copyWith(color: white, fontSize: 25),
                  ),
                ),
              ),

              SizedBox(height: 40),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => registPage()),
                    );
                  },
                  child: Text(
                    "Create new account",
                    style: h2.copyWith(fontSize: 20, fontWeight: .normal),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
