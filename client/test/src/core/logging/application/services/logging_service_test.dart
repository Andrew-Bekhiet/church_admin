import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class RecordingLoggingProvider implements LoggingProvider {
  final List<LogRecord> capturedExceptions = [];

  @override
  List<NavigatorObserver> get navigatorObservers => const [];

  @override
  bool isEnabledBy(LoggingSettings settings) => true;

  @override
  Future<void> initialize(LoggingSettings settings) async {}

  @override
  Future<void> identify(LoggingUser? user) async {}

  @override
  Future<void> setGlobalContext(Json contexts) async {}

  @override
  Future<void> setGlobalTags(Map<String, String> tags) async {}

  @override
  Future<void> recordStep(
    LoggingLevel level,
    String message,
    Json? data,
  ) async {}

  @override
  Future<void> captureException(LogRecord record, Json contexts) async =>
      capturedExceptions.add(record);

  @override
  Future<void> log(
    LoggingLevel level,
    String message,
    Json? attributes,
  ) async {}
}

class UnreachableLoggingProvider extends RecordingLoggingProvider {
  @override
  Future<void> captureException(LogRecord record, Json contexts) async =>
      throw StateError('provider unreachable');
}

class InMemoryLoggingSettingsStore implements LoggingSettingsStore {
  @override
  Future<LoggingSettings> read() async => LoggingSettings.defaults;

  @override
  Future<void> write(LoggingSettings settings) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a provider that fails to capture an exception does not fail the report '
      'or stop the other providers', () async {
    final previousErrorWidgetBuilder = ErrorWidget.builder;
    addTearDown(() => ErrorWidget.builder = previousErrorWidgetBuilder);
    final reachable = RecordingLoggingProvider();
    final logging = LoggingService([
      UnreachableLoggingProvider(),
      reachable,
    ], InMemoryLoggingSettingsStore());
    await logging.initialize();
    addTearDown(logging.dispose);
    final record = LogRecord(
      moduleName: 'Test',
      eventName: 'report',
      error: StateError('original failure'),
      stackTrace: StackTrace.current,
    );

    await expectLater(logging.exception(record), completes);

    expect(reachable.capturedExceptions, [record]);
  });

  testWidgets('a failure reported without its error shows the message of the '
      'report', (tester) async {
    const failure = LogRecord(message: 'the photo was not uploaded');
    final logging = LoggingService([], InMemoryLoggingSettingsStore());
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (homeContext) {
            context = homeContext;

            return const Placeholder();
          },
        ),
      ),
    );

    await logging.showErrorDialogAndReport(context, failure);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(CAErrorDialog),
        matching: find.textContaining('the photo was not uploaded'),
      ),
      findsOneWidget,
    );
  });
}
