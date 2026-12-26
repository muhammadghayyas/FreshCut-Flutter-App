import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddBarberScreen extends StatefulWidget {
  const AddBarberScreen({super.key});

  @override
  State<AddBarberScreen> createState() => _AddBarberScreenState();
}

class _AddBarberScreenState extends State<AddBarberScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController experience = TextEditingController();

  String image = 'assets/images/barber1.jpg';
  bool saving = false;

  List<String> images = [
    'assets/images/barber1.jpg',
    'assets/images/barber2.jpg',
    'assets/images/barber3.jpg',
  ];

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Save barber in Firebase
  Future<void> addBarber() async {
    if (saving) return;

    var years = int.tryParse(experience.text);

    if (name.text.trim().isEmpty || years == null || years < 0) {
      showMessage('Enter valid name and experience');
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      await FirebaseFirestore.instance.collection('barbers').add({
        'name': name.text.trim(),
        'experience': '$years Years Experience',
        'rating': '0.0',
        'image': image,
      });

      if (!mounted) return;

      showMessage('Barber added successfully');
      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;
      showMessage('Unable to add barber');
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
    experience.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Barber'),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 65,
            backgroundImage: AssetImage(image),
          ),

          SizedBox(height: 25),

          TextField(
            controller: name,
            decoration: InputDecoration(
              labelText: 'Barber Name',
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          TextField(
            controller: experience,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Experience in Years',
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 20),

          Text('Select Barber Image'),

          DropdownButton<String>(
            value: image,
            isExpanded: true,
            items: [
              for (String item in images)
                DropdownMenuItem(
                  value: item,
                  child: Text(item.split('/').last),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  image = value;
                });
              }
            },
          ),

          SizedBox(height: 25),

          ElevatedButton(
            onPressed: addBarber,
            child: Text('Add Barber'),
          ),

          if (saving)
            Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}