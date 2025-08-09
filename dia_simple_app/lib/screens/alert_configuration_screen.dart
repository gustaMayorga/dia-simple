import 'package:flutter/material.dart';
import 'package:dia_simple_app/models/alert_configuration.dart';
import 'package:dia_simple_app/services/alert_configuration_service.dart';
import 'package:provider/provider.dart';
import '../providers/help_provider.dart';

class AlertConfigurationScreen extends StatefulWidget {
  const AlertConfigurationScreen({super.key});

  @override
  State<AlertConfigurationScreen> createState() => _AlertConfigurationScreenState();
}

class _AlertConfigurationScreenState extends State<AlertConfigurationScreen> {
  late Future<List<AlertConfiguration>> futureAlertConfigurations;
  final AlertConfigurationService _alertConfigurationService = AlertConfigurationService();

  @override
  void initState() {
    super.initState();
    _loadAlertConfigurations();
  }

  void _loadAlertConfigurations() {
    setState(() {
      futureAlertConfigurations = _alertConfigurationService.getAlertConfigurations();
    });
  }

  Future<void> _addOrEditConfiguration({AlertConfiguration? config}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertConfigurationDialog(config: config, alertConfigurationService: _alertConfigurationService),
    );
    if (result == true) {
      _loadAlertConfigurations();
    }
  }

  Future<void> _deleteConfiguration(int configId) async {
    try {
      await _alertConfigurationService.deleteAlertConfiguration(configId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración de alerta eliminada con éxito')),
      );
      _loadAlertConfigurations();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al eliminar configuración: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Alertas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addOrEditConfiguration(),
          ),
          Consumer<HelpProvider>(
            builder: (context, helpProvider, child) {
              return IconButton(
                icon: Icon(
                  Icons.help_outline,
                  color: helpProvider.isHelpModeEnabled ? Colors.blue : null,
                ),
                onPressed: () {
                  helpProvider.toggleHelpMode();
                },
                tooltip: helpProvider.isHelpModeEnabled ? 'Desactivar modo de ayuda' : 'Activar modo de ayuda',
              );
            },
          ),
        ],
      ),
      body: Consumer<HelpProvider>(
        builder: (context, helpProvider, child) {
          return FutureBuilder<List<AlertConfiguration>>(
            future: futureAlertConfigurations,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No hay configuraciones de alerta.'));
              } else {
                return ListView.separated(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final config = snapshot.data![index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      elevation: 2.0,
                      child: Tooltip(
                        message: helpProvider.isHelpModeEnabled ? 'Toca para editar o eliminar esta configuración de alerta.' : '',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0), // Added padding
                          child: ListTile(
                            title: Tooltip(
                              message: helpProvider.isHelpModeEnabled ? 'Tipo de evento para esta alerta (tarea, ingreso, gasto).' : '',
                              child: Text('Tipo de Evento: ${config.eventType}'),
                            ),
                            subtitle: Tooltip(
                              message: helpProvider.isHelpModeEnabled ? 'Días antes de la fecha de vencimiento, estado de filtro y si la configuración está activa.' : '',
                              child: Text(
                                  'Días antes: ${config.daysBeforeDue}, Estado: ${config.statusFilter ?? 'Cualquiera'}, Activa: ${config.isActive ? 'Sí' : 'No'}'),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Tooltip(
                                  message: helpProvider.isHelpModeEnabled ? 'Editar esta configuración de alerta.' : '',
                                  child: IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _addOrEditConfiguration(config: config),
                                  ),
                                ),
                                Tooltip(
                                  message: helpProvider.isHelpModeEnabled ? 'Eliminar esta configuración de alerta.' : '',
                                  child: IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _deleteConfiguration(config.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => const Divider(height: 1, indent: 16, endIndent: 16),
                );
              }
            },
          );
        },
      ),
    );
  }
}

class AlertConfigurationDialog extends StatefulWidget {
  final AlertConfiguration? config;
  final AlertConfigurationService alertConfigurationService;

  const AlertConfigurationDialog({super.key, this.config, required this.alertConfigurationService});

  @override
  State<AlertConfigurationDialog> createState() => _AlertConfigurationDialogState();
}

class _AlertConfigurationDialogState extends State<AlertConfigurationDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _eventType;
  late int _daysBeforeDue;
  String? _statusFilter;
  late bool _isActive;
  late final AlertConfigurationService _alertConfigurationService;

  final List<String> _eventTypes = ['task', 'income', 'expense'];
  final Map<String, List<String>> _statusFilters = {
    'task': ['false', 'true'], // false for not completed, true for completed
    'income': ['pending', 'paid', 'received'],
    'expense': ['pending', 'paid', 'received'],
  };

  @override
  void initState() {
    super.initState();
    _alertConfigurationService = widget.alertConfigurationService;
    _eventType = widget.config?.eventType ?? _eventTypes.first;
    _daysBeforeDue = widget.config?.daysBeforeDue ?? 1;
    _statusFilter = widget.config?.statusFilter;
    _isActive = widget.config?.isActive ?? true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.config == null ? 'Añadir Configuración de Alerta' : 'Editar Configuración de Alerta'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _eventType,
                decoration: const InputDecoration(labelText: 'Tipo de Evento', border: OutlineInputBorder()),
                items: _eventTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _eventType = value!;
                    _statusFilter = null; // Reset status filter when event type changes
                  });
                },
                validator: (value) => value == null ? 'Por favor, seleccione un tipo de evento' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: _daysBeforeDue.toString(),
                decoration: const InputDecoration(labelText: 'Días antes de la fecha de vencimiento', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingrese un número de días';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Por favor, ingrese un número válido';
                  }
                  return null;
                },
                onSaved: (value) {
                  _daysBeforeDue = int.parse(value!);
                },
              ),
              if (_statusFilters[_eventType] != null) ...[
                const SizedBox(height: 16.0),
                DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: const InputDecoration(labelText: 'Filtrar por Estado', border: OutlineInputBorder()),
                  items: _statusFilters[_eventType]!.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _statusFilter = value;
                    });
                  },
                ),
              ],
              const SizedBox(height: 16.0),
              SwitchListTile(
                title: const Text('Activa'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        Consumer<HelpProvider>(
          builder: (context, helpProvider, child) {
            return helpProvider.isHelpModeEnabled
                ? Tooltip(
                    message: 'Cancela la operación y cierra el diálogo.',
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                  )
                : TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  );
          },
        ),
        Consumer<HelpProvider>(
          builder: (context, helpProvider, child) {
            return helpProvider.isHelpModeEnabled
                ? Tooltip(
                    message: 'Guarda la configuración de alerta. Asegúrate de que todos los campos requeridos estén llenos.',
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          final newConfig = AlertConfigurationCreate(
                            eventType: _eventType,
                            daysBeforeDue: _daysBeforeDue,
                            statusFilter: _statusFilter,
                            isActive: _isActive,
                          );

                          try {
                            if (widget.config == null) {
                              await _alertConfigurationService.createAlertConfiguration(newConfig);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Configuración de alerta creada con éxito')),
                              );
                            } else {
                              await _alertConfigurationService.updateAlertConfiguration(widget.config!.id, newConfig);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Configuración de alerta actualizada con éxito')),
                              );
                            }
                            Navigator.pop(context, true);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error al guardar configuración: $e')),
                            );
                          }
                        }
                      },
                      child: const Text('Guardar'),
                    ),
                  )
                : ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final newConfig = AlertConfigurationCreate(
                          eventType: _eventType,
                          daysBeforeDue: _daysBeforeDue,
                          statusFilter: _statusFilter,
                          isActive: _isActive,
                        );

                        try {
                          if (widget.config == null) {
                            await _alertConfigurationService.createAlertConfiguration(newConfig);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Configuración de alerta creada con éxito')),
                            );
                          } else {
                            await _alertConfigurationService.updateAlertConfiguration(widget.config!.id, newConfig);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Configuración de alerta actualizada con éxito')),
                            );
                          }
                          Navigator.pop(context, true);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error al guardar configuración: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Guardar'),
                  );
          },
        ),
      ],
    );
  }
}
