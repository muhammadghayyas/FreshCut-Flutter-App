import 'my_bookings_screen.dart';
import 'package:flutter/material.dart';

class BookingScreen extends StatefulWidget {
  final String barberName;

  const BookingScreen({
    super.key,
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

  DateTime selectedDate = DateTime.now();

  Map<String, int> services = {
    'Haircut': 400,
    'Beard Trim': 200,
    'Hair Wash': 150,
  };

  List<String> times = [
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  // Select date
  Future<void> selectDate() async {
    DateTime today = DateTime.now();

    var date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(Duration(days: 30)),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Check booking
  void confirmBooking() {
    if (name.text.trim().isEmpty ||
        !RegExp(r'^[0-9]{11}$').hasMatch(phone.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter name and valid phone number')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Booking Summary'),
        content: Text(
          'Name: ${name.text}\n'
              'Phone: ${phone.text}\n'
              'Barber: ${widget.barberName}\n'
              'Service: $service\n'
              'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}\n'
              'Time: $time\n'
              'Total: Rs. ${services[service]}\n'
              'Payment: Cash at Salon\n\n'
              ,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              bookings.add({
                'barber': widget.barberName,
                'customer': name.text,
                'phone': phone.text,
                'service': service,
                'date': '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                'time': time,
                'price': '${services[service]}',
                'status': 'Pending',
              });

              Navigator.pop(dialogContext);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MyBookingsScreen(),
                ),
              );
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        title: Text('Book Appointment'),
      ),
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
            decoration: InputDecoration(
              labelText: 'Your Name',
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          TextField(
            controller: phone,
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
              if (value != null) {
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
              for (String item in times)
                DropdownMenuItem(
                  value: item,
                  child: Text(item),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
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

          SizedBox(height: 15),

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
        ],
      ),
    );
  }
}