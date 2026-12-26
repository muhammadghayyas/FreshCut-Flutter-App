import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final db = FirebaseFirestore.instance;

const Map<String, int> services = {
  'Haircut': 400,
  'Beard Trim': 200,
  'Hair Wash': 150,
};

const Map<String, int> hours = {
  '10:00 AM': 10,
  '11:00 AM': 11,
  '12:00 PM': 12,
  '02:00 PM': 14,
  '03:00 PM': 15,
  '04:00 PM': 16,
};

// Pakistan time
DateTime pakistanTime(DateTime date) {
  return date.toUtc().add(Duration(hours: 5));
}

// Display booking date
String bookingDate(Timestamp stamp) {
  var date = pakistanTime(stamp.toDate());
  String time = '';

  for (var item in hours.entries) {
    if (item.value == date.hour) {
      time = item.key;
    }
  }

  return '${date.day}/${date.month}/${date.year} - $time';
}

// Show message
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

// Confirmation dialog
Future<bool> confirm(
    BuildContext context,
    String title,
    String message,
    ) async {
  var result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Confirm'),
        ),
      ],
    ),
  );

  return result == true;
}

// Cancel booking and release time slot
Future<void> cancelBooking(String id, String slotId) async {
  var batch = db.batch();

  batch.update(db.collection('bookings').doc(id), {
    'status': 'Cancelled',
  });

  batch.delete(db.collection('slots').doc(slotId));

  await batch.commit();
}