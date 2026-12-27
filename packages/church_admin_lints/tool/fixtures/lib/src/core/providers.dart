class ProviderContainer {
  T read<T>(Object provider) => throw UnimplementedError();
}

class ProviderScope {
  static ProviderContainer containerOf(Object context, {bool listen = true}) =>
      globalProviderContainer;
}

final globalProviderContainer = ProviderContainer();
