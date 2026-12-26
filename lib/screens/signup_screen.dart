import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  bool hidePassword = true;
  bool loading = false;

  // Create account
  Future<void> signup() async {
    if (loading) return;

    if (name.text.trim().isEmpty ||
        !email.text.contains('@') ||
        password.text.length < 6) {
      showMessage('Enter valid name, email and password');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      var user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await user.updateDisplayName(name.text.trim());
      }

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      showMessage('Account created successfully');
      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      showMessage(e.code);
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('Sign Up'),
      ),
      body: ListView(
        padding: EdgeInsets.all(25),
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 150,
          ),

          SizedBox(height: 20),

          Text(
            'Create Account',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text('Join FreshCut today!'),

          SizedBox(height: 25),

          TextField(
            controller: name,
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 15),

          TextField(
            controller: password,
            obscureText: hidePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(Icons.visibility),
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
            onPressed: signup,
            child: Text('Create Account'),
          ),

          if (loading)
            Center(
              child: CircularProgressIndicator(),
            ),

          TextButton(
            onPressed: () {
              if (!loading) {
                Navigator.pop(context);
              }
            },
            child: Text('Already have an account? Login'),
          ),
        ],
      ),
    );
  }
}