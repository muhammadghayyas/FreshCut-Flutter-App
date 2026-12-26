import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'barber_detail_screen.dart';

class BarbersScreen extends StatefulWidget {
  const BarbersScreen({super.key});

  @override
  State<BarbersScreen> createState() => _BarbersScreenState();
}

class _BarbersScreenState extends State<BarbersScreen> {
  String search = '';

  final barberStream = FirebaseFirestore.instance
      .collection('barbers')
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(15),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search barber',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                search = value;
              });
            },
          ),
        ),

        Expanded(
          child: StreamBuilder(
            stream: barberStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Unable to load barbers'));
              }

              var data = snapshot.data;

              if (data == null) {
                return Center(child: CircularProgressIndicator());
              }

              List<Map<String, dynamic>> barbers = [];

              for (var doc in data.docs) {
                var barber = doc.data();

                if (barber['active'] == false) {
                  continue;
                }

                String name = barber['name'];

                if (name.toLowerCase().contains(search.toLowerCase())) {
                  barber['id'] = doc.id;
                  barbers.add(barber);
                }
              }

              if (barbers.isEmpty) {
                return Center(child: Text('No barber found'));
              }

              return ListView.builder(
                itemCount: barbers.length,
                itemBuilder: (context, index) {
                  var barber = barbers[index];

                  return Card(
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(12),
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage(barber['image']),
                      ),
                      title: Text(
                        barber['name'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(barber['experience']),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber),
                              SizedBox(width: 5),
                              Text(barber['rating']),
                            ],
                          ),
                        ],
                      ),
                      trailing: Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BarberDetailScreen(
                              barberId: barber['id'],
                              name: barber['name'],
                              experience: barber['experience'],
                              rating: barber['rating'],
                              image: barber['image'],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}