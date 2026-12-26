import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';
import 'add_barber_screen.dart';
import 'manage_barbers_screen.dart';
import 'admin_bookings_screen.dart';
import 'booking_data.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
    );
  }

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  // Dashboard card
  Widget statCard(String title, String value) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),

      body: StreamBuilder(
        stream: db.collection('barbers').snapshots(),
        builder: (context, barberSnapshot) {
          if (barberSnapshot.hasError) {
            return Center(child: Text('Unable to load barbers'));
          }

          var barberData = barberSnapshot.data;

          if (barberData == null) {
            return Center(child: CircularProgressIndicator());
          }

          int totalBarbers = 0;

          for (var doc in barberData.docs) {
            if (doc.data()['active'] != false) {
              totalBarbers++;
            }
          }

          return StreamBuilder(
            stream: db.collection('bookings').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Unable to load bookings'));
              }

              var data = snapshot.data;

              if (data == null) {
                return Center(child: CircularProgressIndicator());
              }

              int total = data.docs.length;
              int pending = 0;
              int completed = 0;
              int cancelled = 0;

              int totalIncome = 0;
              int monthlyIncome = 0;

              var today = pakistanTime(DateTime.now());

              // Count bookings and income
              for (var doc in data.docs) {
                var booking = doc.data();

                if (booking['status'] == 'Pending') {
                  pending++;
                }

                if (booking['status'] == 'Completed') {
                  completed++;

                  if (booking['paid'] == true) {
                    int price = booking['price'];
                    totalIncome += price;

                    var paidAt = booking['paidAt'];

                    if (paidAt is Timestamp) {
                      var date = pakistanTime(paidAt.toDate());

                      if (date.month == today.month &&
                          date.year == today.year) {
                        monthlyIncome += price;
                      }
                    }
                  }
                }

                if (booking['status'] == 'Cancelled') {
                  cancelled++;
                }
              }

              return ListView(
                padding: EdgeInsets.all(15),
                children: [
                  Text(
                    'Welcome, Admin!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text('Manage your FreshCut business.'),

                  SizedBox(height: 20),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.25,
                    children: [
                      statCard('Active Barbers', '$totalBarbers'),
                      statCard('Total Bookings', '$total'),
                      statCard('Pending Bookings', '$pending'),
                      statCard('Completed Bookings', '$completed'),
                      statCard('Cancelled Bookings', '$cancelled'),
                      statCard('Monthly Income', 'Rs. $monthlyIncome'),
                      statCard('Total Income', 'Rs. $totalIncome'),
                    ],
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () {
                      openPage(context, AddBarberScreen());
                    },
                    child: Text('Add New Barber'),
                  ),

                  SizedBox(height: 15),

                  ElevatedButton(
                    onPressed: () {
                      openPage(context, ManageBarbersScreen());
                    },
                    child: Text('Manage Barbers'),
                  ),

                  SizedBox(height: 15),

                  ElevatedButton(
                    onPressed: () {
                      openPage(context, AdminBookingsScreen());
                    },
                    child: Text('Manage Appointments'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}