import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parkit_front/services/CacheHelper.dart';
import 'package:parkit_front/const/constants.dart';
import 'package:parkit_front/views/StartScreen.dart';
import 'dart:convert';
import '../../models/user.dart';
import '../../services/userService.dart'; // Make sure this is where userProvider is defined

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;
 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),title: const Text('כניסה ')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _signIn,
              child:
                  _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }
   Future<void> _signIn() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    print('[SignIn] Start sign-in with username="$username"');

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = 'Username and password are required');
      print('[SignIn] Validation failed: username or password empty');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/signin'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );

      print('[SignIn] Response status code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        final user = User.fromJson(data);

        print(
          '[SignIn] Sign-in successful. Saving user to cache: id=${user.id}',
        );
        await CacheHelper.saveUser(user.id, json.encode(user.toJson()));

        print('[SignIn] User saved in cache');

        ref.invalidate(userProvider);

        if (context.mounted) {
          print('[SignIn] Navigating to StartScreen');
              ref.watch(userProvider);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => StartScreen()),
          );
        }
      } else if (response.statusCode == 401) {
        setState(() => _error = 'Invalid username or password');
        print('[SignIn] Invalid credentials');
      } else {
        setState(() => _error = 'Server error: ${response.statusCode}');
        print('[SignIn] Server error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Error: ${e.toString()}');
      print('[SignIn] Exception during sign-in: $e');
    } finally {
      setState(() => _isLoading = false);
      print('[SignIn] Sign-in process completed');
    }
  }
}
