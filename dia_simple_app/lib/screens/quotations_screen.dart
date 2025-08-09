import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/quotation_model.dart';
import 'add_quotation_screen.dart'; // La crearemos en el siguiente paso
import 'edit_quotation_screen.dart'; // Importamos la pantalla de edición

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({super.key});

  @override
  State<QuotationsScreen> createState() => _QuotationsScreenState();
}

class _QuotationsScreenState extends State<QuotationsScreen> {
  late Future<List<Quotation>> futureQuotations;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchQuotations();
  }

  void _fetchQuotations() {
    setState(() {
      // TODO: Implementar quotations en backend
      // futureQuotations = apiService.getQuotations();
      futureQuotations = Future.value(<Quotation>[]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotizaciones'),
      ),
      body: FutureBuilder<List<Quotation>>(
        future: futureQuotations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No se encontraron cotizaciones.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Quotation quotation = snapshot.data![index];
                return ListTile(
                  title: Text(quotation.description),
                  subtitle: Text('Monto: \${quotation.amount.toStringAsFixed(2)} - Estado: ${quotation.status ?? 'N/A'}'),
                  trailing: Text('Fecha: ${quotation.date.toLocal().toString().split(' ').first}'),
                  onTap: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditQuotationScreen(quotation: quotation)));
                    if (result == true) {
                      _fetchQuotations(); // Recargar la lista si se modificó/eliminó la cotización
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
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddQuotationScreen()));
          if (result == true) {
            _fetchQuotations(); // Recargar la lista si se añadió una cotización
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
