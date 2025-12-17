import '../../../core/mvi/base_intent.dart';
import '../../../models/event_model.dart';

class EventIntent extends BaseIntent {
  const EventIntent();
}

class LoadEventsIntent extends EventIntent {
  const LoadEventsIntent();
}

class RefreshEventsIntent extends EventIntent {
  const RefreshEventsIntent();
}

class CreateEventIntent extends EventIntent {
  final EventModel event;
  const CreateEventIntent(this.event);
}

class UpdateEventIntent extends EventIntent {
  final int id;
  final EventModel event;
  const UpdateEventIntent(this.id, this.event);
}

class DeleteEventIntent extends EventIntent {
  final int id;
  const DeleteEventIntent(this.id);
}

