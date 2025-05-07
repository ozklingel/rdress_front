import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parkit_front/models/ParkingPlace.dart';
import 'package:parkit_front/services/ParkingService.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

// This provider stores the search query entered by the user
final searchQueryProvider = StateProvider<String>((ref) => '');

// This provider watches the search query and fetches parking places based on the provided address.
final parkingPlacesProvider = FutureProvider.family<List<ParkingPlace>, String>((ref, addressQuery) async {
  if (addressQuery.trim().isEmpty) {
    return []; // Return empty list if no address is provided
  }

  // Call the filterParkingPlaces method to get the filtered parking places
  final places = await ParkingService().filterParkingPlaces(addressQuery);
  return places; // Return the list of parking places filtered by the address
});
