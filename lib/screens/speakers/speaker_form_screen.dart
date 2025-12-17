import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart';
import '../../providers/speaker_provider.dart';
import '../../models/speaker_model.dart';

class SpeakerFormScreen extends StatefulWidget {
  final SpeakerModel? speaker;

  const SpeakerFormScreen({super.key, this.speaker});

  @override
  State<SpeakerFormScreen> createState() => _SpeakerFormScreenState();
}

class _SpeakerFormScreenState extends State<SpeakerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _bioController;
  late TextEditingController _emailController;
  late TextEditingController _companyController;
  late DateTime _dateNac;
  String? _emailError; // Error específico del email
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.speaker?.nombre ?? '');
    _bioController = TextEditingController(text: widget.speaker?.bio ?? '');
    _emailController = TextEditingController(text: widget.speaker?.email ?? '');
    _companyController = TextEditingController(text: widget.speaker?.company ?? '');
    
    // Fecha por defecto: 30 años atrás
    final now = DateTime.now();
    final defaultDate = DateTime(now.year - 30, now.month, now.day);
    _dateNac = widget.speaker?.dateNac ?? defaultDate;
    
    // Validar que la fecha esté en el rango válido (18-100 años)
    final minDate = DateTime(now.year - 100, now.month, now.day);
    final maxDate = DateTime(now.year - 18, now.month, now.day);
    
    if (_dateNac.isAfter(maxDate) || _dateNac.isBefore(minDate)) {
      _dateNac = defaultDate;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  Future<void> _saveSpeaker() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ Validar edad mínima de 18 años
    final now = DateTime.now();
    final eighteenYearsAgo = DateTime(now.year - 18, now.month, now.day);
    
    if (_dateNac.isAfter(eighteenYearsAgo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El speaker debe tener al menos 18 años'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    
    // Validar edad máxima razonable (100 años)
    final oneHundredYearsAgo = DateTime(now.year - 100, now.month, now.day);
    if (_dateNac.isBefore(oneHundredYearsAgo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor verifica la fecha de nacimiento'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final speaker = SpeakerModel(
      id: widget.speaker?.id,
      nombre: _nombreController.text.trim(),
      bio: _bioController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
      dateNac: _dateNac,
    );

    final provider = Provider.of<SpeakerProvider>(context, listen: false);
    final success = widget.speaker == null
        ? await provider.createSpeaker(speaker)
        : await provider.updateSpeaker(speaker.id!, speaker);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.speaker == null ? 'Speaker creado' : 'Speaker actualizado'),
        ),
      );
      Navigator.pop(context);
    } else {
      final errorMsg = provider.error ?? 'Error al guardar speaker';
      
      // Si el error es sobre email duplicado, mostrarlo en el campo
      if (errorMsg.toLowerCase().contains('correo') || errorMsg.toLowerCase().contains('email')) {
        setState(() {
          _emailError = errorMsg;
          _autovalidateMode = AutovalidateMode.always;
        });
        _formKey.currentState!.validate();
      } else {
        // Para otros errores, mostrar en SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.speaker == null ? 'Nuevo Speaker' : 'Editar Speaker'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person),
                  hintText: 'Nombre completo del speaker',
                ),
                maxLength: 255,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  if (value.length > 255) {
                    return 'El nombre no puede superar los 255 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  hintText: 'ejemplo@gmail.com',
                ),
                validator: (value) {
                  // Si hay un error del backend, mostrarlo
                  if (_emailError != null) {
                    return _emailError;
                  }
                  
                  if (value == null || value.isEmpty) {
                    return 'El email es obligatorio';
                  }
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value)) {
                    return 'Ingresa un email válido';
                  }
                  return null;
                },
                onChanged: (value) {
                  // Limpiar el error cuando el usuario cambie el email
                  if (_emailError != null) {
                    setState(() {
                      _emailError = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Compañía (opcional)',
                  prefixIcon: Icon(Icons.business),
                  hintText: 'Empresa donde trabaja',
                ),
                maxLength: 255,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(
                  labelText: 'Biografía',
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Descripción profesional del speaker',
                ),
                maxLines: 4,
                maxLength: 1000,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La biografía es obligatoria';
                  }
                  if (value.length > 1000) {
                    return 'La biografía no puede superar los 1000 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.cake),
                title: const Text('Fecha de Nacimiento'),
                subtitle: Text(dateFormat.format(_dateNac)),
                trailing: const Icon(Icons.edit),
                onTap: () {
                  final now = DateTime.now();
                  // Edad mínima: 18 años
                  final maxDate = DateTime(now.year - 18, now.month, now.day);
                  // Edad máxima: 100 años
                  final minDate = DateTime(now.year - 100, now.month, now.day);
                  
                  DatePicker.showDatePicker(
                    context,
                    showTitleActions: true,
                    minTime: minDate,
                    maxTime: maxDate,
                    onConfirm: (date) {
                      setState(() => _dateNac = date);
                    },
                    currentTime: _dateNac.isBefore(maxDate) && _dateNac.isAfter(minDate) 
                        ? _dateNac 
                        : DateTime(now.year - 30, now.month, now.day),
                    locale: LocaleType.es,
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveSpeaker,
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

