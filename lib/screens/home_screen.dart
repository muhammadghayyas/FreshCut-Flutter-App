import 'package:flutter/material.dart';
import 'barbers_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  List<String> titles = [
    'FreshCut',
    'Our Barbers',
    'My Profile',
  ];

  List<IconData> icons = [
    Icons.home,
    Icons.content_cut,
    Icons.person,
  ];

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  // Service Card
  Widget serviceCard(String name, String price, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(name),
        trailing: Text(price),
      ),
    );
  }

  // Home Page
  Widget homePage() {
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        Text(
          'Welcome to FreshCut!',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text('Find your barber and book your appointment.'),

        SizedBox(height: 20),

        // Banner Image
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.asset(
            'assets/images/banner.png',
            width: double.infinity,
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(height: 20),

        ElevatedButton(
          onPressed: () {
            changePage(1);
          },
          child: Text('Explore Barbers'),
        ),

        SizedBox(height: 25),

        Text(
          'Popular Services',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 10),

        serviceCard('Haircut', 'Rs. 400', Icons.content_cut),
        serviceCard('Beard Trim', 'Rs. 200', Icons.face),
        serviceCard('Hair Wash', 'Rs. 150', Icons.water_drop),

        SizedBox(height: 20),

        Text(
          'Great Hair. Better You.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      homePage(),
      BarbersScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
      ),

      // Drawer
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Image.asset(
                'assets/images/logo.png',
              ),
            ),

            for (int i = 0; i < titles.length; i++)
              ListTile(
                leading: Icon(icons[i]),
                title: Text(titles[i]),
                onTap: () {
                  changePage(i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),

      body: pages[selectedIndex],

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: changePage,
        selectedItemColor: Color(0xFF205E50),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.content_cut),
            label: 'Barbers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}