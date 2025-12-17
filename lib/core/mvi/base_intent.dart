/// Intent base para el patrón MVI
/// Los Intents representan las acciones del usuario
abstract class BaseIntent {
  const BaseIntent();
}

/// Intent para cargar datos
class LoadIntent extends BaseIntent {
  const LoadIntent();
}

/// Intent para refrescar datos
class RefreshIntent extends BaseIntent {
  const RefreshIntent();
}

