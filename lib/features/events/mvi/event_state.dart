import '../../../core/mvi/base_state.dart';
import '../../../models/event_model.dart';

class EventState extends BaseState {
  final List<EventModel> events;
  final bool isLoading;
  final String? error;

  const EventState({
    this.events = const [],
    this.isLoading = false,
    this.error,
  });

  EventState copyWith({
    List<EventModel>? events,
    bool? isLoading,
    String? error,
  }) {
    return EventState(
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool get hasError => error != null;
  bool get isEmpty => events.isEmpty && !isLoading && error == null;
}

