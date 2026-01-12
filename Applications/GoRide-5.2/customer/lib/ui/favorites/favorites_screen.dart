import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<dynamic> _favorites = [];
  bool _isLoading = true;
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedIcon = 'home';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/mobile/favorites');
      if (response['success']) {
        setState(() {
          _favorites = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addFavorite() async {
    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    try {
      final response = await ApiService.post('/mobile/favorites', {
        'name': _nameController.text,
        'address': _addressController.text,
        'icon': _selectedIcon,
        'latitude': 0.0,
        'longitude': 0.0,
      });
      if (response['success']) {
        Get.back();
        Get.snackbar('Success', 'Favorite added', backgroundColor: Colors.green, colorText: Colors.white);
        _loadFavorites();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add favorite');
    }
  }

  Future<void> _deleteFavorite(int id) async {
    try {
      final response = await ApiService.delete('/mobile/favorites/$id');
      if (response['success']) {
        Get.snackbar('Deleted', 'Favorite removed', backgroundColor: Colors.orange, colorText: Colors.white);
        _loadFavorites();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete');
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    _addressController.clear();
    _selectedIcon = 'home';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Favorite Location'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name (e.g., Home)', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 16),
                const Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: [
                    _iconChoice(Icons.home, 'home', setState),
                    _iconChoice(Icons.work, 'work', setState),
                    _iconChoice(Icons.favorite, 'favorite', setState),
                    _iconChoice(Icons.location_pin, 'location', setState),
                    _iconChoice(Icons.star, 'star', setState),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
            ElevatedButton(onPressed: _addFavorite, child: const Text('ADD')),
          ],
        ),
      ),
    );
  }

  Widget _iconChoice(IconData icon, String value, StateSetter setState) {
    return GestureDetector(
      onTap: () => setState(() => _selectedIcon = value),
      child: CircleAvatar(
        backgroundColor: _selectedIcon == value ? Colors.blue : Colors.grey.shade200,
        child: Icon(icon, color: _selectedIcon == value ? Colors.white : Colors.grey.shade600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Locations')),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark_border, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No favorites yet', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      const Text('Add your frequent locations for quick booking'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) => _buildFavoriteCard(_favorites[index]),
                ),
    );
  }

  Widget _buildFavoriteCard(dynamic fav) {
    final name = fav['name'] ?? '';
    final address = fav['address'] ?? '';
    final iconName = fav['icon'] ?? 'home';
    final iconMap = {'home': Icons.home, 'work': Icons.work, 'favorite': Icons.favorite, 'location': Icons.location_pin, 'star': Icons.star};
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.blue.shade100, child: Icon(iconMap[iconName] ?? Icons.location_pin, color: Colors.blue)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(address, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.navigation, color: Colors.blue)),
            IconButton(onPressed: () => _deleteFavorite(int.parse(fav['id'].toString())), icon: const Icon(Icons.delete, color: Colors.red)),
          ],
        ),
      ),
    );
  }
}



