import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'my_bookings_screen.dart';
import 'booking_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    var user = FirebaseAuth.instance.currentUser;

    String name = 'Guest User';
    String email = 'Login to book appointments';
    String buttonText = 'Log In';

    if (user != null) {
      name = 'FreshCut Customer';
      email = '${user.email}';
      buttonText = 'Log Out';

      var displayName = user.displayName;

      if (displayName != null && displayName.isNotEmpty) {
        name = displayName;
      }
    }

    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        SizedBox(height: 20),

        CircleAvatar(
          radius: 50,
          child: Icon(Icons.person, size: 60),
        ),

        SizedBox(height: 15),

        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(email, textAlign: TextAlign.center),

        SizedBox(height: 30),

        Card(
          child: ListTile(
            leading: Icon(Icons.calendar_month),
            title: Text('My Bookings'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              if (user == null) {
                showMessage(context, 'Please login first');
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyBookingsScreen(),
                  ),
                );
              }
            },
          ),
        ),

        Card(
          child: ListTile(
            leading: Icon(Icons.help_outline),
            title: Text('Help & Support'),
            onTap: () {
              showMessage(context, 'Welcome to FreshCut Support');
            },
          ),
        ),

        SizedBox(height: 25),

        ElevatedButton(
          onPressed: () => logout(context),
          child: Text(buttonText),
        ),
      ],
    );
  }
}