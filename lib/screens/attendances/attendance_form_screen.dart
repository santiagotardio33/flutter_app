import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/participant_provider.dart';
import '../../models/attendance_model.dart';

class AttendanceFormScreen extends StatefulWidget {
  final AttendanceModel? attendance;

  const AttendanceFormScreen({super.key, this.attendance});

  @override
  State<AttendanceFormScreen> createState() => _AttendanceFormScreenState();
}

class _AttendanceFormScreenState extends State<AttendanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedSessionId;
  int? _selectedParticipantId;

  @override
  void initState() {
    super.initState();
    _selectedSessionId = widget.attendance?.sessionId;
    _selectedParticipantId = widget.attendance?.participantId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SessionProvider>(context, listen: false).loadSessions();
      Provider.of<ParticipantProvider>(context, listen: false).loadParticipants();
    });
  }

  Future<void> _saveAttendance() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSessionId == null || _selectedParticipantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una sesión y un participante'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final attendance = AttendanceModel(
      id: widget.attendance?.id,
      sessionId: _selectedSessionId!,
      participantId: _selectedParticipantId!,
      attendedAt: widget.attendance?.attendedAt ?? DateTime.now(),
    );

    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    final success = widget.attendance == null
        ? await provider.createAttendance(attendance)
        : await provider.updateAttendance(attendance.id!, attendance);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.attendance == null ? 'Asistencia registrada' : 'Asistencia actualizada'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar asistencia'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.attendance == null ? 'Nueva Asistencia' : 'Editar Asistencia'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Consumer<SessionProvider>(
                builder: (context, sessionProvider, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedSessionId,
                    decoration: const InputDecoration(
                      labelText: 'Sesión',
                      prefixIcon: Icon(Icons.schedule),
                    ),
                    items: sessionProvider.sessions.map((session) {
                      return DropdownMenuItem<int>(
                        value: session.id,
                        child: Text(session.title),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedSessionId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona una sesión';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveAttendance,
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

