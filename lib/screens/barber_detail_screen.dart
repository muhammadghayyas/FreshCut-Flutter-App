import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'booking_screen.dart';
import 'booking_data.dart';

class BarberDetailScreen extends StatelessWidget {
  final String barberId;
  final String name;
  final String experience;
  final String image;
  final String rating;

  const BarberDetailScreen({
    super.key,
    required this.barberId,
    required this.name,
    required this.experience,
    required this.image,
    required this.rating,
  });

  void openBooking(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      showMessage(context, 'Please login to book an appointment');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          barberId: barberId,
          barberName: name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Barber Details')),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 75,
              backgroundImage: AssetImage(image),
            ),
          ),

          SizedBox(height: 15),

          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(experience, textAlign: TextAlign.center),

          SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: Colors.amber),
              SizedBox(width: 5),
              Text('$rating Rating'),
            ],
          ),

          SizedBox(height: 25),

          Text(
            'About',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            '$name is a professional barber specializing in haircuts and beard styling.',
          ),

          SizedBox(height: 25),

          Text(
            'Available Services',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 10),

          for (var item in services.entries)
            Card(
              child: ListTile(
                title: Text(item.key),
                trailing: Text('Rs. ${item.value}'),
              ),
            ),

          SizedBox(height: 25),

          ElevatedButton(
            onPressed: () => openBooking(context),
            child: Text('Book Appointment'),
          ),
        ],
      ),
    );
  }
}