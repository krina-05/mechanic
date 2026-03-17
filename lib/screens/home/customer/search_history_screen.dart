import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<String> searchHistory = [];
  final TextEditingController _controller = TextEditingController();


Future<void> useCurrentLocation() async {
  LocationPermission permission = await Geolocator.requestPermission();

  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return;
  }

  Position position = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  String locationText =
      "${position.latitude}, ${position.longitude}";

  Navigator.pop(context, locationText);
}

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      searchHistory = prefs.getStringList('history') ?? [];
    });
  }

  Future<void> saveSearch(String value) async {
    final prefs = await SharedPreferences.getInstance();

    if (!searchHistory.contains(value)) {
      searchHistory.insert(0, value);
      await prefs.setStringList('history', searchHistory);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Search Location")),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Enter location",
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) async {
                if (value.isNotEmpty) {
                  await saveSearch(value);
                  Navigator.pop(context, value);
                }
              },
            ),
          ),
ListTile(
      leading: const Icon(Icons.my_location, color: Colors.blue),
      title: const Text(
        "Use Current Location",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      onTap: useCurrentLocation,
    ),
          const Divider(),

          Expanded(
            child: searchHistory.isEmpty
                ? const Center(child: Text("No Search History"))
                : ListView.builder(
                    itemCount: searchHistory.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const Icon(Icons.history),
                        title: Text(searchHistory[index]),
                        onTap: () {
                          Navigator.pop(context, searchHistory[index]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}