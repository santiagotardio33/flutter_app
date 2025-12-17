import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart';
import '../../providers/participant_provider.dart';
import '../../models/participant_model.dart';

class ParticipantFormScreen extends StatefulWidget {
  final ParticipantModel? participant;

  const ParticipantFormScreen({super.key, this.participant});

  @override
  State<ParticipantFormScreen> createState() => _ParticipantFormScreenState();
}

class _ParticipantFormScreenState extends State<ParticipantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _emailController;
  late TextEditingController _companyController;
  late TextEditingController _phoneController;
  late DateTime _dateNac;
  String? _emailError; // Error específico del email
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.participant?.nombre ?? '');
    _emailController = TextEditingController(text: widget.participant?.email ?? '');
    _companyController = TextEditingController(text: widget.participant?.company ?? '');
    _phoneController = TextEditingController(text: widget.participant?.phone ?? '');
    
    // Fecha por defecto: 30 años atrás
    final now = DateTime.now();
    final defaultDate = DateTime(now.year - 30, now.month, now.day);
    _dateNac = widget.participant?.dateNac ?? defaultDate;
    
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
    _emailController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveParticipant() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ Validar edad mínima de 18 años
    final now = DateTime.now();
    final eighteenYearsAgo = DateTime(now.year - 18, now.month, now.day);
    
    if (_dateNac.isAfter(eighteenYearsAgo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El participante debe tener al menos 18 años'),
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

    final participant = ParticipantModel(
      id: widget.participant?.id,
      nombre: _nombreController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      dateNac: _dateNac,
    );

    final provider = Provider.of<ParticipantProvider>(context, listen: false);
    final success = widget.participant == null
        ? await provider.createParticipant(participant)
        : await provider.updateParticipant(participant.id!, participant);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.participant == null ? 'Participante creado' : 'Participante actualizado'),
        ),
      );
      Navigator.pop(context);
    } else {
      final errorMsg = provider.error ?? 'Error al guardar participante';
      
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
        title: Text(widget.participant == null ? 'Nuevo Participante' : 'Editar Participante'),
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
                  hintText: 'Nombre completo del participante',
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
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Teléfono (opcional)',
                  prefixIcon: Icon(Icons.phone),
                ),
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
                onPressed: _saveParticipant,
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

