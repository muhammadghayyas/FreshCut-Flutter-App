import 'package:flutter/material.dart';
import 'booking_screen.dart';

class BarberDetailScreen extends StatelessWidget {
  final String name;
  final String experience;
  final String image;
  final String rating;

  const BarberDetailScreen({
    super.key,
    required this.name,
    required this.experience,
    required this.image,
    required this.rating,
  });

  Widget service(String name, String time, String price) {
    return Card(
      child: ListTile(
        title: Text(name),
        subtitle: Text(time),
        trailing: Text(price),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Barber Details'),
      ),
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

          Text(
            experience,
            textAlign: TextAlign.center,
          ),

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

          SizedBox(height: 8),

          Text(
            '$name is a professional barber specializing in haircuts and beard styling.',
            style: TextStyle(fontSize: 16),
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

          service('Haircut', '30 Minutes', 'Rs. 400'),
          service('Beard Trim', '20 Minutes', 'Rs. 200'),
          service('Hair Wash', '15 Minutes', 'Rs. 150'),

          SizedBox(height: 25),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingScreen(
                    barberName: name,
                  ),
                ),
              );
            },
            child: Text('Book Appointment'),
          ),
        ],
      ),
    );
  }
}