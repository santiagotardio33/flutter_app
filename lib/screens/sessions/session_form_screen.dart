import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart';
import '../../providers/session_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/speaker_provider.dart';
import '../../models/session_model.dart';

class SessionFormScreen extends StatefulWidget {
  final SessionModel? session;

  const SessionFormScreen({super.key, this.session});

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _startTime;
  late DateTime _endTime;
  int? _selectedEventId;
  int? _selectedSpeakerId;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.session?.title ?? '');
    _descriptionController = TextEditingController(text: widget.session?.description ?? '');
    _startTime = widget.session?.startTime ?? DateTime.now();
    _endTime = widget.session?.endTime ?? DateTime.now().add(const Duration(hours: 1));
    _selectedEventId = widget.session?.eventId;
    _selectedSpeakerId = widget.session?.speakerId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).loadEvents();
      Provider.of<SpeakerProvider>(context, listen: false).loadSpeakers();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveSession() async {
    // Validar que la hora de fin sea mayor o igual que la hora de inicio
    if (_endTime.isBefore(_startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La hora de fin debe ser mayor o igual que la hora de inicio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    if (_selectedEventId == null || _selectedSpeakerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un evento y un speaker'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final session = SessionModel(
      id: widget.session?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      eventId: _selectedEventId!,
      speakerId: _selectedSpeakerId!,
    );

    final provider = Provider.of<SessionProvider>(context, listen: false);
    final success = widget.session == null
        ? await provider.createSession(session)
        : await provider.updateSession(session.id!, session);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.session == null ? 'Sesión creada' : 'Sesión actualizada'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar sesión'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session == null ? 'Nueva Sesión' : 'Editar Sesión'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título de la Sesión',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La descripción es obligatoria';
                  }
                  return null;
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
              const SizedBox(height: 16),
              Consumer<SpeakerProvider>(
                builder: (context, speakerProvider, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedSpeakerId,
                    decoration: const InputDecoration(
                      labelText: 'Speaker',
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: speakerProvider.speakers.map((speaker) {
                      return DropdownMenuItem<int>(
                        value: speaker.id,
                        child: Text(speaker.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedSpeakerId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un speaker';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Hora de Inicio'),
                subtitle: Text(dateFormat.format(_startTime)),
                onTap: () {
                  DatePicker.showDateTimePicker(
                    context,
                    showTitleActions: true,
                    minTime: DateTime.now(),
                    maxTime: DateTime.now().add(const Duration(days: 365)),
                    onConfirm: (date) {
                      setState(() {
                        _startTime = date;
                        // Si la hora de fin es menor que la nueva hora de inicio, ajustarla
                        if (_endTime.isBefore(_startTime)) {
                          _endTime = _startTime.add(const Duration(hours: 1));
                        }
                      });
                    },
                    currentTime: _startTime,
                  );
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.access_time_filled),
                title: const Text('Hora de Fin'),
                subtitle: Text(dateFormat.format(_endTime)),
                onTap: () {
                  DatePicker.showDateTimePicker(
                    context,
                    showTitleActions: true,
                    minTime: _startTime, // La hora de fin no puede ser menor que la de inicio
                    maxTime: DateTime.now().add(const Duration(days: 365)),
                    onConfirm: (date) {
                      // Validar que la hora seleccionada no sea menor que la hora de inicio
                      if (date.isBefore(_startTime)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('La hora de fin debe ser mayor o igual que la hora de inicio'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      setState(() => _endTime = date);
                    },
                    currentTime: _endTime.isBefore(_startTime) ? _startTime.add(const Duration(hours: 1)) : _endTime,
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveSession,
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

