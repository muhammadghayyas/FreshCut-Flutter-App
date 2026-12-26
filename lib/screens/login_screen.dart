import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  bool hidePassword = true;
  bool loading = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Login customer or guest
  Future<void> login(bool guest) async {
    if (loading) return;

    if (!guest) {
      if (email.text.isEmpty || password.text.isEmpty) {
        showMessage('Enter email and password');
        return;
      }
    }

    setState(() {
      loading = true;
    });

    try {
      Widget page = HomeScreen();

      if (guest) {
        await FirebaseAuth.instance.signOut();
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        var user = FirebaseAuth.instance.currentUser;

        if (user != null) {
          var doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(GetOptions(source: Source.server));

          var data = doc.data();

          if (data != null && data['role'] == 'admin') {
            page = AdminScreen();
          }
        }
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => page),
      );
    } on FirebaseAuthException {
      if (!mounted) return;
      showMessage('Login failed. Check email and password');
    } catch (e) {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      showMessage('Unable to check account role');
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    IconData passwordIcon = Icons.visibility_off;

    if (!hidePassword) {
      passwordIcon = Icons.visibility;
    }

    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(25),
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 190,
            ),

            SizedBox(height: 20),

            Text(
              'Welcome Back',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text('Login to book your next haircut.'),

            SizedBox(height: 30),

            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            TextField(
              controller: password,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(passwordIcon),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
              ),
            ),

            SizedBox(height: 25),

            ElevatedButton(
              onPressed: () {
                login(false);
              },
              child: Text('Log In'),
            ),

            if (loading)
              Center(child: CircularProgressIndicator()),

            TextButton(
              onPressed: () {
                login(true);
              },
              child: Text('Continue as Guest'),
            ),

            TextButton(
              onPressed: () {
                if (!loading) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SignupScreen(),
                    ),
                  );
                }
              },
              child: Text("Don't have an account? Sign Up"),
            ),
          ],
        ),
      ),
    );
  }
}