import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/registration_provider.dart';
import '../../providers/participant_provider.dart';
import '../../providers/event_provider.dart';
import '../../models/registration_model.dart';

class RegistrationFormScreen extends StatefulWidget {
  final RegistrationModel? registration;

  const RegistrationFormScreen({super.key, this.registration});

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedParticipantId;
  int? _selectedEventId;

  @override
  void initState() {
    super.initState();
    _selectedParticipantId = widget.registration?.participantId;
    _selectedEventId = widget.registration?.eventId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ParticipantProvider>(context, listen: false).loadParticipants();
      Provider.of<EventProvider>(context, listen: false).loadEvents();
    });
  }

  Future<void> _saveRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedParticipantId == null || _selectedEventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un participante y un evento'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final registration = RegistrationModel(
      id: widget.registration?.id,
      participantId: _selectedParticipantId!,
      eventId: _selectedEventId!,
      registeredAt: widget.registration?.registeredAt ?? DateTime.now(),
    );

    final provider = Provider.of<RegistrationProvider>(context, listen: false);
    final success = widget.registration == null
        ? await provider.createRegistration(registration)
        : await provider.updateRegistration(registration.id!, registration);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.registration == null ? 'Registro creado' : 'Registro actualizado'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar registro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.registration == null ? 'Nuevo Registro' : 'Editar Registro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Consumer<ParticipantProvider>(
                builder: (context, participantProvider, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedParticipantId,
                    decoration: const InputDecoration(
                      labelText: 'Participante',
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: participantProvider.participants.map((participant) {
                      return DropdownMenuItem<int>(
                        value: participant.id,
                        child: Text(participant.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedParticipantId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un participante';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Consumer<EventProvider>(
                builder: (context, eventProvider, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedEventId,
                    decoration: const InputDecoration(
                      labelText: 'Evento',
                      prefixIcon: Icon(Icons.event),
                    ),
                    items: eventProvider.events.map((event) {
                      return DropdownMenuItem<int>(
                        value: event.id,
                        child: Text(event.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedEventId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un evento';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveRegistration,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

