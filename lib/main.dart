import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parking App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Inter',
      ),
      //home: const ParkingSearchPage(), //remove this
      home: const HomePage(), //add this
    );
  }
}

//add this
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking App'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ParkingSearchPage(),
                  ),
                );
              },
              child: const Text('Search Parking'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ParkingAddPage(),
                  ),
                );
              },
              child: const Text('Add Parking Place'),
            ),
          ],
        ),
      ),
    );
  }
}

class ParkingSearchPage extends StatefulWidget {
  const ParkingSearchPage({super.key});

  @override
  _ParkingSearchPageState createState() => _ParkingSearchPageState();
}

class _ParkingSearchPageState extends State<ParkingSearchPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _ownerController = TextEditingController();
  final TextEditingController _timePeriodController = TextEditingController();
  bool _isConnectedToElectricity = false;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Base URL for your Flask API.  Change this to your actual server address.
  final String _baseUrl = 'http://127.0.0.1:5000/driver';

  Future<void> _searchParkingPlaces() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _searchResults = []; // Clear previous results
    });

    try {
      // Build the URL with query parameters.
      final Uri url = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'address': _addressController.text,
          'owner': _ownerController.text,
          'time_period': _timePeriodController.text,
          'is_connected_to_electricity': _isConnectedToElectricity.toString(),
        },
      );

      // Send the GET request.
      final response = await http.get(url);

      // Handle the response.
      if (response.statusCode == 200) {
        // Parse the JSON response.
        final List<dynamic> data = json.decode(response.body);
        // Convert the parsed data into a list of maps
        _searchResults = List<Map<String, dynamic>>.from(data);
      } else {
        // Handle errors from the API.
        _errorMessage =
            'Failed to search: ${response.statusCode} - ${response.body}';
      }
    } catch (error) {
      // Handle network errors or other exceptions.
      _errorMessage = 'Error: $error';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _ownerController.dispose();
    _timePeriodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Place Search'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Input fields for the search criteria
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ownerController,
                decoration: const InputDecoration(
                  labelText: 'Owner',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _timePeriodController,
                decoration: const InputDecoration(
                  labelText: 'Time Period',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Electricity:'),
                  Checkbox(
                    value: _isConnectedToElectricity,
                    onChanged: (bool? value) {
                      setState(() {
                        _isConnectedToElectricity = value ?? false;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Search button
              ElevatedButton(
                onPressed: _isLoading ? null : _searchParkingPlaces,
                // Disable button while loading
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Search'),
              ),
              const SizedBox(height: 20),
              // Display error message
              if (_errorMessage.isNotEmpty)
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              // Display search results
              const Text(
                'Search Results:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (_searchResults.isEmpty && !_isLoading && _errorMessage.isEmpty)
                const Text('No parking places found matching the criteria.'),
              // Build the list view.
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(), //  to avoid conflicts with the SingleChildScrollView
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final place = _searchResults[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${place['id']}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Address: ${place['address']}'),
                          Text('Owner: ${place['owner']}'),
                          Text('Time Period: ${place['time_period'] ?? 'N/A'}'), // Handle null
                          Text(
                              'Electricity: ${place['is_connected_to_electricity'] ? 'Yes' : 'No'}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//created new widget for add parking page
class ParkingAddPage extends StatefulWidget {
  const ParkingAddPage({super.key});

  @override
  _ParkingAddPageState createState() => _ParkingAddPageState();
}

class _ParkingAddPageState extends State<ParkingAddPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _ownerController = TextEditingController();
  final TextEditingController _timePeriodController = TextEditingController();
  bool _isConnectedToElectricity = false;
  bool _isLoading = false;
  String _errorMessage = '';

  // Base URL for your Flask API.  Change this to your actual server address.
  final String _baseUrl = 'http://127.0.0.1:5000/owner';

  Future<void> _addParkingPlace() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Build the URL for the add endpoint.
      final Uri url = Uri.parse('$_baseUrl/add');

      // Prepare the data to send in the request body.
      final Map<String, dynamic> data = {
        'address': _addressController.text,
        'owner': _ownerController.text,
        'time_period': _timePeriodController.text,
        'is_connected_to_electricity': _isConnectedToElectricity,
      };
      final String body = json.encode(data);

      // Send the POST request.
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      // Handle the response.
      if (response.statusCode == 201) {
        // Parse the JSON response.
        final Map<String, dynamic> newParkingPlace = json.decode(response.body);
        // Show a success message or update the list.
        //setState(() {
        //  _searchResults.add(newParkingPlace); // removed this as add page should not show search results
        //});
        _showSuccessSnackBar('Parking place added successfully!');
        _clearInputFields(); //clear fields after success
      } else {
        // Handle errors from the API.
        _errorMessage =
            'Failed to add parking place: ${response.statusCode} - ${response.body}';
      }
    } catch (error) {
      // Handle network errors or other exceptions.
      _errorMessage = 'Error: $error';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearInputFields() {
    _addressController.clear();
    _ownerController.clear();
    _timePeriodController.clear();
    _isConnectedToElectricity =
        false; // Reset the checkbox, important for the next addition
  }

  @override
  void dispose() {
    _addressController.dispose();
    _ownerController.dispose();
    _timePeriodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Parking Place'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Input fields for the add parking form
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ownerController,
                decoration: const InputDecoration(
                  labelText: 'Owner',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _timePeriodController,
                decoration: const InputDecoration(
                  labelText: 'Time Period',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Electricity:'),
                  Checkbox(
                    value: _isConnectedToElectricity,
                    onChanged: (bool? value) {
                      setState(() {
                        _isConnectedToElectricity = value ?? false;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Add Parking Place button
              ElevatedButton(
                onPressed: _isLoading ? null : _addParkingPlace,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Add Parking Place'),
              ),
              const SizedBox(height: 20),
              // Display error message
              if (_errorMessage.isNotEmpty)
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

