import 'package:flutter/material.dart';
import '../services/client_service.dart';
import '../models/client.dart';
import 'add_client_screen.dart'; // Importamos la nueva pantalla
import 'client_detail_screen.dart'; // Importamos la pantalla de detalle

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  late Future<List<Client>> futureClients;
  final ClientService _clientService = ClientService();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchClients();
  }

  void _fetchClients({String? name, String? email, String? phone}) {
    setState(() {
      _isLoading = true;
    });
    _clientService.getClients(name: name, email: email, phone: phone).then((clients) {
      setState(() {
        futureClients = Future.value(clients);
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _isLoading = false;
        // Manejar el error, quizás mostrar un mensaje al usuario
        print('Error al cargar clientes: $error');
      });
    });
  }

  void _onSearchChanged(String text) {
    _fetchClients(name: text, email: text, phone: text); // Busca en todos los campos relevantes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar clientes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _fetchClients();
                  },
                ),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Client>>(
              future: futureClients,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron clientes.'));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      Client client = snapshot.data![index];
                      return ListTile(
                        title: Text(client.name),
                        subtitle: Text(client.email),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (context) => ClientDetailScreen(client: client)));
                          _fetchClients(); // Recargar la lista si se modificó el cliente (o se volvió de la pantalla de detalle)
                        },
                      );
                    },
                  );
                }
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddClientScreen()));
          if (result == true) {
            _fetchClients(); // Recargar la lista si se añadió un cliente
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}