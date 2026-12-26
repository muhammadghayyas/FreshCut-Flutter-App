import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_data.dart';

class AdminBookingsScreen extends StatelessWidget {
  const AdminBookingsScreen({super.key});

  // Update booking status
  Future<void> changeStatus(
      BuildContext context,
      String id,
      String slotId,
      String status,
      ) async {
    String message = 'Cancel this appointment?';

    if (status == 'Completed') {
      message = 'Service completed and cash received?';
    }

    bool result = await confirm(
      context,
      'Update Appointment',
      message,
    );

    if (!result || !context.mounted) return;

    try {
      if (status == 'Completed') {
        await db.collection('bookings').doc(id).update({
          'status': 'Completed',
          'paid': true,
          'paidAt': FieldValue.serverTimestamp(),
        });
      } else {
        await cancelBooking(id, slotId);
      }
    } catch (e) {
      if (context.mounted) {
        showMessage(context, 'Unable to update booking');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Appointments')),
      body: StreamBuilder(
        stream: db.collection('bookings').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load bookings'));
          }

          var data = snapshot.data;

          if (data == null) {
            return Center(child: CircularProgressIndicator());
          }

          if (data.docs.isEmpty) {
            return Center(child: Text('No appointments found'));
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
                        booking['customer'],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Divider(),

                      Text('Phone: ${booking['phone']}'),
                      Text('Barber: ${booking['barberName']}'),
                      Text('Service: ${booking['service']}'),
                      Text(bookingDate(booking['startAt'])),
                      Text('Total: Rs. ${booking['price']}'),
                      Text('Status: ${booking['status']}'),

                      if (booking['paid'] == true)
                        Text('Payment Received'),

                      if (booking['status'] == 'Pending')
                        Wrap(
                          children: [
                            if (!booking['startAt'].toDate()
                                .isAfter(DateTime.now()))
                              TextButton(
                                onPressed: () {
                                  changeStatus(
                                    context,
                                    doc.id,
                                    booking['slotId'],
                                    'Completed',
                                  );
                                },
                                child: Text('Complete & Paid'),
                              ),

                            TextButton(
                              onPressed: () {
                                changeStatus(
                                  context,
                                  doc.id,
                                  booking['slotId'],
                                  'Cancelled',
                                );
                              },
                              child: Text('Cancel'),
                            ),
                          ],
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