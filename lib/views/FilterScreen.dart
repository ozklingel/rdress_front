// ignore: file_names
// ignore: file_names
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parkit_front/views/ParkingDetailScreen.dart';
import 'package:parkit_front/views/providers/parking_provider.dart';

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  final TextEditingController _controller = TextEditingController();
  bool showMap = false;
  // ignore: unused_field
  bool hasSearched = false;

  @override
  Widget build(BuildContext context) {
    // Watch the searchQueryProvider to get the current search query
    final addressQuery = ref.watch(searchQueryProvider);
    final parkingAsync =
        hasSearched
            ? ref.watch(
              parkingPlacesProvider(addressQuery),
            ) // Use the query to fetch filtered places
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Parking'),
        actions: [
          IconButton(
            icon: Icon(showMap ? Icons.list : Icons.map),
            onPressed: () => setState(() => showMap = !showMap),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Search by Address',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    // Update the search query in the provider when the user presses "Search"
                    ref.read(searchQueryProvider.notifier).state =
                        _controller.text;
                    setState(
                      () => hasSearched = true,
                    ); // Mark that the search has been made
                  },
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
          if (!hasSearched)
            const Expanded(
              child: Center(
                child: Text('Enter address and press search to see results'),
              ),
            )
          else
            Expanded(
              child: parkingAsync!.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data:
                    (places) =>
                        showMap
                            ? Text("d")
                            // ? GoogleMap(
                            //   initialCameraPosition: const CameraPosition(
                            //     target: LatLng(37.7749, -122.4194),
                            //     zoom: 12,
                            //   ),
                            //   onMapCreated:
                            //       (controller) => _mapController = controller,
                            //   markers:
                            //       places
                            //           .map(
                            //             (p) => Marker(
                            //               markerId: MarkerId(p.id),
                            //               position: LatLng(
                            //                 p.latitude,
                            //                 p.longitude,
                            //               ),
                            //               infoWindow: InfoWindow(
                            //                 title: p.owner,
                            //                 snippet: p.address,
                            //                 onTap: () {
                            //                   Navigator.push(
                            //                     context,
                            //                     MaterialPageRoute(
                            //                       builder:
                            //                           (context) =>
                            //                               ParkingDetailScreen(
                            //                                 place: p,
                            //                               ),
                            //                     ),
                            //                   );
                            //                 },
                            //               ),
                            //             ),
                            //           )
                            //           .toSet(),
                            // )
                            : ListView.builder(
                              itemCount: places.length,
                              itemBuilder: (context, index) {
                                final place = places[index];
                                return ListTile(
                                  title: Text(place.address),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => ParkingDetailScreen(
                                              place: place,
                                            ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
              ),
            ),
        ],
      ),
    );
  }
}
