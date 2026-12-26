import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'booking_data.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  Future<void> cancel(
      BuildContext context,
      String id,
      String slotId,
      ) async {
    bool result = await confirm(
      context,
      'Cancel Booking',
      'Are you sure you want to cancel?',
    );

    if (!result || !context.mounted) return;

    try {
      await cancelBooking(id, slotId);
    } catch (e) {
      if (context.mounted) {
        showMessage(context, 'Unable to cancel booking');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('My Bookings')),
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('My Bookings')),
      body: StreamBuilder(
        stream: db.collection('bookings')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load bookings'));
          }

          var data = snapshot.data;

          if (data == null) {
            return Center(child: CircularProgressIndicator());
          }

          if (data.docs.isEmpty) {
            return Center(child: Text('No bookings found'));
          }

          return ListView.builder(
            itemCount: data.docs.length,
            itemBuilder: (context, index) {
              var doc = data.docs[index];
              var booking = doc.data();

              return Card(
                margin: EdgeInsets.all(12),
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking['barberName'],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Divider(),

                      Text('Service: ${booking['service']}'),
                      Text(bookingDate(booking['startAt'])),
                      Text('Total: Rs. ${booking['price']}'),
                      Text('Status: ${booking['status']}'),

                      if (booking['paid'] == true)
                        Text('Payment Received'),

                      if (booking['status'] == 'Pending' &&
                          booking['startAt'].toDate()
                              .isAfter(DateTime.now()))
                        TextButton(
                          onPressed: () {
                            cancel(context, doc.id, booking['slotId']);
                          },
                          child: Text('Cancel Booking'),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}