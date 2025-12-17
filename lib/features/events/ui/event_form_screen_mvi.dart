import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../models/event_model.dart';
import '../mvi/event_viewmodel.dart';
import '../mvi/event_intent.dart';

class EventFormScreenMVI extends StatefulWidget {
  final EventModel? event;

  const EventFormScreenMVI({super.key, this.event});

  @override
  State<EventFormScreenMVI> createState() => _EventFormScreenMVIState();
}

class _EventFormScreenMVIState extends State<EventFormScreenMVI> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.event?.name ?? '');
    _descriptionController = TextEditingController(text: widget.event?.description ?? '');
    _locationController = TextEditingController(text: widget.event?.location ?? '');
    _startDate = widget.event?.startDate ?? DateTime.now();
    _endDate = widget.event?.endDate ?? DateTime.now().add(const Duration(hours: 2));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveEvent() async {
    // Validar que la fecha de fin sea mayor o igual que la fecha de inicio
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha de fin debe ser mayor o igual que la fecha de inicio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final event = EventModel(
      id: widget.event?.id,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
    );

    final viewModel = Provider.of<EventViewModel>(context, listen: false);
    
    final success = widget.event == null
        ? await viewModel.createEvent(event)
        : await viewModel.updateEvent(event.id!, event);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.event == null ? 'Evento creado' : 'Evento actualizado'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar evento'),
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
        title: Text(widget.event == null ? 'Nuevo Evento' : 'Editar Evento'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingMD,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Nombre del Evento',
                controller: _nameController,
                prefixIcon: Icons.event,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Descripción',
                controller: _descriptionController,
                prefixIcon: Icons.description,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La descripción es obligatoria';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Ubicación',
                controller: _locationController,
                prefixIcon: Icons.location_on,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La ubicación es obligatoria';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Fecha y Hora de Inicio'),
                subtitle: Text(dateFormat.format(_startDate)),
                onTap: () {
                  DatePicker.showDateTimePicker(
                    context,
                    showTitleActions: true,
                    minTime: DateTime.now(),
                    maxTime: DateTime.now().add(const Duration(days: 365)),
                    onConfirm: (date) {
                      setState(() {
                        _startDate = date;
                        // Si la fecha de fin es menor que la nueva fecha de inicio, ajustarla
                        if (_endDate.isBefore(_startDate)) {
                          _endDate = _startDate.add(const Duration(hours: 1));
                        }
                      });
                    },
                    currentTime: _startDate,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: const Icon(Icons.access_time_filled),
                title: const Text('Fecha y Hora de Fin'),
                subtitle: Text(dateFormat.format(_endDate)),
                onTap: () {
                  DatePicker.showDateTimePicker(
                    context,
                    showTitleActions: true,
                    minTime: _startDate, // La fecha de fin no puede ser menor que la de inicio
                    maxTime: DateTime.now().add(const Duration(days: 365)),
                    onConfirm: (date) {
                      // Validar que la fecha seleccionada no sea menor que la fecha de inicio
                      if (date.isBefore(_startDate)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('La fecha de fin debe ser mayor o igual que la fecha de inicio'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      setState(() => _endDate = date);
                    },
                    currentTime: _endDate.isBefore(_startDate) ? _startDate.add(const Duration(hours: 1)) : _endDate,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                text: 'Guardar',
                onPressed: _isSaving ? null : _saveEvent,
                isLoading: _isSaving,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

