import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_data.dart';
import 'my_bookings_screen.dart';

class BookingScreen extends StatefulWidget {
  final String barberId;
  final String barberName;

  const BookingScreen({
    super.key,
    required this.barberId,
    required this.barberName,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();

  String service = 'Haircut';
  String time = '10:00 AM';

  DateTime selectedDate = pakistanTime(DateTime.now());
  bool saving = false;

  // Select date
  Future<void> selectDate() async {
    if (saving) return;

    var now = pakistanTime(DateTime.now());
    var today = DateTime(now.year, now.month, now.day);

    var initial = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    if (initial.isBefore(today)) {
      initial = today;
    }

    var date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(Duration(days: 30)),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Save appointment
  Future<void> confirmBooking() async {
    if (saving) return;

    var user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage(context, 'Please login first');
      return;
    }

    if (name.text.trim().isEmpty ||
        !RegExp(r'^03[0-9]{9}$').hasMatch(phone.text.trim())) {
      showMessage(context, 'Enter valid name and phone number');
      return;
    }

    var hour = hours[time];
    var price = services[service];

    if (hour == null || price == null) return;

    var start = DateTime.utc(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour,
    ).subtract(Duration(hours: 5));

    if (!start.isAfter(DateTime.now())) {
      showMessage(context, 'Please select a future time');
      return;
    }

    String slotId =
        '${widget.barberId}_${start.millisecondsSinceEpoch}';

    var booking = db.collection('bookings').doc();
    var slot = db.collection('slots').doc(slotId);

    var details = {
      'userId': user.uid,
      'barberId': widget.barberId,
      'barberName': widget.barberName,
      'customer': name.text.trim(),
      'phone': phone.text.trim(),
      'service': service,
      'startAt': Timestamp.fromDate(start),
      'price': price,
      'status': 'Pending',
      'paid': false,
      'paidAt': null,
      'slotId': slotId,
    };

    setState(() {
      saving = true;
    });

    try {
      bool result = await confirm(
        context,
        'Confirm Appointment',
        '${widget.barberName}\n'
            '$service\n'
            '${bookingDate(Timestamp.fromDate(start))}\n'
            'Total: Rs. $price\n'
            'Payment: Cash at Salon',
      );

      if (!result || !mounted) return;

      bool saved = await db.runTransaction<bool>((transaction) async {
        var check = await transaction.get(slot);

        if (check.exists) {
          return false;
        }

        transaction.set(booking, details);
        transaction.set(slot, {'bookingId': booking.id});

        return true;
      });

      if (!mounted) return;

      if (!saved) {
        showMessage(context, 'This time is already booked');
        return;
      }

      showMessage(context, 'Booking successful');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MyBookingsScreen()),
      );
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Unable to save booking');
      }
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book Appointment')),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Text(
            'Barber: ${widget.barberName}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 20),

          TextField(
            controller: name,
            enabled: !saving,
            decoration: InputDecoration(
              labelText: 'Your Name',
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          TextField(
            controller: phone,
            enabled: !saving,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          Text('Select Service', style: TextStyle(fontSize: 20)),

          DropdownButton<String>(
            value: service,
            isExpanded: true,
            items: [
              for (String item in services.keys)
                DropdownMenuItem(
                  value: item,
                  child: Text(item),
                ),
            ],
            onChanged: (value) {
              if (value != null && !saving) {
                setState(() {
                  service = value;
                });
              }
            },
          ),

          SizedBox(height: 20),

          Text('Select Date', style: TextStyle(fontSize: 20)),

          OutlinedButton.icon(
            onPressed: selectDate,
            icon: Icon(Icons.calendar_month),
            label: Text(
              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            ),
          ),

          SizedBox(height: 20),

          Text('Select Time', style: TextStyle(fontSize: 20)),

          DropdownButton<String>(
            value: time,
            isExpanded: true,
            items: [
              for (String item in hours.keys)
                DropdownMenuItem(
                  value: item,
                  child: Text(item),
                ),
            ],
            onChanged: (value) {
              if (value != null && !saving) {
                setState(() {
                  time = value;
                });
              }
            },
          ),

          SizedBox(height: 20),

          Card(
            child: ListTile(
              leading: Icon(Icons.payments),
              title: Text('Payment Method'),
              subtitle: Text('Cash at Salon'),
            ),
          ),

          Divider(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: TextStyle(fontSize: 18)),
              Text(
                'Rs. ${services[service]}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          SizedBox(height: 25),

          ElevatedButton(
            onPressed: confirmBooking,
            child: Text('Confirm Booking'),
          ),

          if (saving)
            Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}