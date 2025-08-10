import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await ApiService.fetchCategories();
      setState(() {
        _categories = cats;
      });
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  void _showAddCategoryDialog() {
    final TextEditingController _controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Category'),
        content: TextField(controller: _controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newCategory = _controller.text.trim();
              if (newCategory.isNotEmpty) {
                try {
                  await ApiService.addCategory(newCategory);
                  Navigator.pop(context);
                  _loadCategories(); // Refresh
                } catch (e) {
                  print("Add category failed: $e");
                }
              }
            },
            child: const Text('Add'),
          )
        ],
      ),
    );
  }

  void _showEditCategoryDialog(String oldName) {
  final TextEditingController _controller = TextEditingController(text: oldName);
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Edit Category'),
      content: TextField(controller: _controller),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final newName = _controller.text.trim();
            if (newName.isNotEmpty && newName != oldName) {
              try {
                await ApiService.updateCategory(oldName, newName);
                Navigator.pop(context);
                _loadCategories();
              } catch (e) {
                print("Edit category failed: $e");
              }
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

void _confirmDeleteCategory(String name) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete Category'),
      content: Text('Are you sure you want to delete "$name"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            try {
              await ApiService.deleteCategory(name);
              Navigator.pop(context);
              _loadCategories();
            } catch (e) {
              print("Delete category failed: $e");
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Categories")),
      body: _categories.isEmpty
          ? const Center(child: Text("No categories found."))
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return ListTile(
                    leading: const Icon(Icons.folder),
                    title: Text(_categories[index]),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            _showEditCategoryDialog(_categories[index]);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _confirmDeleteCategory(_categories[index]);
                          },
                        ),
                      ],
                    ),
                  );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
