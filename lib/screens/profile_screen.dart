import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'my_bookings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void logout(BuildContext context) {
    bookings.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
    );
  }

  void showMessage(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'FreshCut Customer',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          'Welcome to your profile',
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 30),

        Card(
          child: ListTile(
            leading: Icon(Icons.person),
            title: Text('Personal Information'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              showMessage(
                context,
                'Personal Information',
                'Account details will appear after Firebase login.',
              );
            },
          ),
        ),

        Card(
          child: ListTile(
            leading: Icon(Icons.calendar_month),
            title: Text('My Bookings'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyBookingsScreen(),
                ),
              );
            },
          ),
        ),

        Card(
          child: ListTile(
            leading: Icon(Icons.help_outline),
            title: Text('Help & Support'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              showMessage(
                context,
                'Help & Support',
                'FreshCut helps you find barbers and book appointments easily.',
              );
            },
          ),
        ),

        SizedBox(height: 25),

        ElevatedButton(
          onPressed: () {
            logout(context);
          },
          child: Text('Log Out'),
        ),
      ],
    );
  }
}