import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({Key? key}) : super(key: key);

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  List<dynamic> _contacts = [];
  bool _isLoading = true;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _relationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/mobile/emergency-contacts');
      if (response['success']) {
        setState(() {
          _contacts = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addContact() async {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    try {
      final response = await ApiService.post('/mobile/emergency-contacts', {
        'name': _nameController.text,
        'phone': _phoneController.text,
        'relationship': _relationController.text,
        'is_primary': _contacts.isEmpty,
      });
      if (response['success']) {
        Get.back();
        Get.snackbar('Success', 'Emergency contact added', backgroundColor: Colors.green, colorText: Colors.white);
        _loadContacts();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add contact');
    }
  }

  Future<void> _deleteContact(int id) async {
    try {
      final response = await ApiService.delete('/mobile/emergency-contacts/$id');
      if (response['success']) {
        Get.snackbar('Deleted', 'Contact removed', backgroundColor: Colors.orange, colorText: Colors.white);
        _loadContacts();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete');
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    _phoneController.clear();
    _relationController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Emergency Contact'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
              const SizedBox(height: 16),
              TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)), keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              TextField(controller: _relationController, decoration: const InputDecoration(labelText: 'Relationship (e.g., Mother)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.family_restroom))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(onPressed: _addContact, child: const Text('ADD')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      floatingActionButton: _contacts.length < 3 ? FloatingActionButton(onPressed: _showAddDialog, child: const Icon(Icons.add)) : null,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.red.shade50,
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.red.shade700),
                const SizedBox(width: 12),
                Expanded(child: Text('These contacts will be notified automatically if you trigger SOS during a ride.', style: TextStyle(fontSize: 13, color: Colors.red.shade700))),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _contacts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.contact_emergency, size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('No emergency contacts', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                            const SizedBox(height: 8),
                            const Text('Add contacts for safety during rides'),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(onPressed: _showAddDialog, icon: const Icon(Icons.add), label: const Text('ADD CONTACT')),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) => _buildContactCard(_contacts[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(dynamic contact) {
    final name = contact['name'] ?? '';
    final phone = contact['phone'] ?? '';
    final relation = contact['relationship'] ?? '';
    final isPrimary = contact['is_primary'] == true || contact['is_primary'] == 1;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.red.shade100, child: Text(name[0].toUpperCase(), style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold))),
        title: Row(
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (isPrimary) ...[
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)), child: const Text('PRIMARY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(phone),
            if (relation.isNotEmpty) Text(relation, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
        trailing: IconButton(onPressed: () => _deleteContact(int.parse(contact['id'].toString())), icon: const Icon(Icons.delete, color: Colors.red)),
        isThreeLine: true,
      ),
    );
  }
}



