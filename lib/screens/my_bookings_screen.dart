import 'package:flutter/material.dart';

List<Map<String, String>> bookings = [];

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {

  void cancelBooking(int index) {
    setState(() {
      bookings[index]['status'] = 'Cancelled';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Bookings'),
      ),
      body: Column(
        children: [
          if (bookings.isEmpty)
            Padding(
              padding: EdgeInsets.all(30),
              child: Text('No bookings found'),
            ),

          Expanded(
            child: ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                var booking = bookings[index];

                return Card(
                  margin: EdgeInsets.all(12),
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${booking['barber']}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Divider(),

                        Text('Service: ${booking['service']}'),
                        Text('Date: ${booking['date']}'),
                        Text('Time: ${booking['time']}'),
                        Text('Total: Rs. ${booking['price']}'),
                        Text('Status: ${booking['status']}'),

                        SizedBox(height: 10),

                        if (booking['status'] == 'Pending')
                          TextButton(
                            onPressed: () {
                              cancelBooking(index);
                            },
                            child: Text('Cancel Booking'),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}