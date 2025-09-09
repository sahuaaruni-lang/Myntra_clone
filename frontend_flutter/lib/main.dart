import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyntraApp());

class MyntraApp extends StatelessWidget {
  const MyntraApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Myntra Clone',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  List<dynamic> banners = [];
  List<dynamic> categories = [];
  List<dynamic> products = [];
  bool loading = false;
  String apiBase = const String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:8080'); // Android emulator

  @override
  void initState() {
    super.initState();
    fetchAll();
  }

  Future<void> fetchAll() async {
    setState(() => loading = true);
    try {
      final b = await http.get(Uri.parse('$apiBase/api/banners'));
      final c = await http.get(Uri.parse('$apiBase/api/categories'));
      final p = await http.get(Uri.parse('$apiBase/api/products'));
      if (b.statusCode == 200) banners = json.decode(b.body);
      if (c.statusCode == 200) categories = json.decode(c.body);
      if (p.statusCode == 200) products = json.decode(p.body);
    } catch (_) {}
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_outlined),
            SizedBox(width: 8),
            Text('Myntra'),
          ],
        ),
        actions: const [Icon(Icons.search)],
      ),
      body: loading ? const Center(child: CircularProgressIndicator()) : _buildTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.category_outlined), label: 'Categories'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Bag'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildTab() {
    if (_tab == 0) return _homeTab();
    if (_tab == 1) return _categoriesTab();
    return const Center(child: Text('Static screen (demo)'));
  }

  Widget _homeTab() {
    return RefreshIndicator(
      onRefresh: fetchAll,
      child: ListView(
        children: [
          _bannerCarousel(),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Trending Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          _productGrid(),
        ],
      ),
    );
  }

  Widget _bannerCarousel() {
    if (banners.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 160,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: banners.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(width: 1),
            ),
            child: Center(child: Text(banners[i]['title'] ?? 'Banner')),
          ),
        ),
      ),
    );
  }

  Widget _categoriesTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final c = categories[i];
        return Card(
          child: Center(child: Text(c['name'] ?? 'Category')),
        );
      },
    );
  }

  Widget _productGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.68,
      ),
      itemCount: products.length,
      itemBuilder: (_, i) {
        final p = products[i];
        return Card(
          clipBehavior: Clip.hardEdge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Container(alignment: Alignment.center, child: const Icon(Icons.image))),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p['name'] ?? 'Product', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('₹${p['price'] ?? 0}'),
                    if (p['discount'] != null) Text('${p['discount']}% OFF', style: const TextStyle(fontSize: 12)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(onPressed: (){}, icon: const Icon(Icons.favorite_border)),
                    )
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
