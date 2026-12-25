import 'package:flutter/material.dart';
import 'barber_detail_screen.dart';

class BarbersScreen extends StatefulWidget {
  const BarbersScreen({super.key});

  @override
  State<BarbersScreen> createState() => _BarbersScreenState();
}

class _BarbersScreenState extends State<BarbersScreen> {
  String search = '';

  List<Map<String, String>> barbers = [
    {
      'name': 'Khalil',
      'experience': '5 Years Experience',
      'rating': '4.9',
      'image': 'assets/images/barber1.jpg',
    },
    {
      'name': 'Ahmed',
      'experience': '3 Years Experience',
      'rating': '4.7',
      'image': 'assets/images/barber2.jpg',
    },
    {
      'name': 'Sunain',
      'experience': '4 Years Experience',
      'rating': '4.8',
      'image': 'assets/images/barber3.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> result = [];

    for (var barber in barbers) {
      if (barber['name']!
          .toLowerCase()
          .contains(search.toLowerCase())) {
        result.add(barber);
      }
    }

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

        if (result.isEmpty)
          Text('No barber found'),

        Expanded(
          child: ListView.builder(
            itemCount: result.length,
            itemBuilder: (context, index) {
              var barber = result[index];

              return Card(
                margin: EdgeInsets.all(10),
                child: ListTile(
                  contentPadding: EdgeInsets.all(12),

                  leading: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(barber['image']!),
                  ),

                  title: Text(
                    barber['name']!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(barber['experience']!),

                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber),
                          SizedBox(width: 5),
                          Text(barber['rating']!),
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
                          name: barber['name']!,
                          experience: barber['experience']!,
                          rating: barber['rating']!,
                          image: barber['image']!,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}