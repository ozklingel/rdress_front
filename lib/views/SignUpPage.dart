import 'package:flutter/material.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Navigate back or to the main app page
            Navigator.pop(context);
          },
          child: const Text('Sign Up'),
        ),
      ),
    );
  }
}
