import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category_model.dart';
import 'add_category_screen.dart'; // La crearemos en el siguiente paso
import 'edit_category_screen.dart'; // La crearemos en el siguiente paso

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> futureCategories;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  void _fetchCategories() {
    setState(() {
      futureCategories = apiService.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
      ),
      body: FutureBuilder<List<Category>>(
        future: futureCategories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No se encontraron categorías.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Category category = snapshot.data![index];
                return ListTile(
                  title: Text(category.name),
                  onTap: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditCategoryScreen(category: category)));
                    if (result == true) {
                      _fetchCategories(); // Recargar la lista si se modificó/eliminó la categoría
                    }
                  },
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddCategoryScreen()));
          if (result == true) {
            _fetchCategories(); // Recargar la lista si se añadió una categoría
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
