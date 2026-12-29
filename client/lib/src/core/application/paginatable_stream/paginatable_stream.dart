import 'dart:async';
import 'dart:math' as math;

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_data.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

/// A concrete implementation of [PaginatableStreamBase<T, P>] that handles pagination logic.
///
/// This class manages a realtime list of items that are loaded in pages, using a factory function
/// to fetch each page independently. It maintains the current state of pagination and provides methods
/// to dynamically listen to each page.
///
/// ## Usage:
/// ```dart
/// final paginatedStream = PaginatableStream<User>(
///   factory: (cursor, pageIndex, pageSize) => fetchUsers(cursor, pageSize),
///   pageSize: 20,
/// );
///
/// // Listen to the stream
/// paginatedStream.listen((allUsers) {
///   // Handle the list of all fetched users
/// });
///
/// // Listen the next page
/// await paginatedStream.listenToNextPage();
/// ```
class PaginatableStream<T, P> extends PaginatableStreamBase<T> {
  static const int defaultPageSize = 100;

  static PaginatableStream<T, String?> withSearch<T>({
    required PaginatableStreamFactory<T, String?> factory,
    required Stream<String?> searchStream,
    int pageSize = defaultPageSize,
  }) => PaginatableStream(
    factory: factory,
    parametersStream: searchStream,
    pageSize: pageSize,
  );

  @override
  final int pageSize;

  final BehaviorSubject<PaginatableStreamData<T>> _subject = BehaviorSubject();
  late final StreamSubscription<PaginatableStreamData<T>> _subjectSubscription;

  final BehaviorSubject<int> _pageIndex = BehaviorSubject.seeded(0);

  final BehaviorSubject<bool> _onLoadingChanged = BehaviorSubject.seeded(true);

  final Future<void> Function()? _onDispose;

  @override
  bool get hasMore => _subject.valueOrNull?.hasMore ?? false;

  @override
  int get currentPageIndex => _pageIndex.value;

  @override
  List<T> get currentItems => _subject.valueOrNull?.items ?? [];

  @override
  T? get currentCursor => _subject.valueOrNull?.cursor;

  @override
  int? get currentTotalCount => _subject.valueOrNull?.totalCount;

  @override
  bool get isLoading => _onLoadingChanged.value;

  @override
  Stream<bool> get onLoadingChanged => _onLoadingChanged.stream.distinct();

  @override
  Stream<int?> get totalCountStream =>
      _subject.map((e) => e.totalCount).distinct();

  @override
  bool get isBroadcast => _subject.isBroadcast;

  PaginatableStream({
    required Stream<P> parametersStream,
    required PaginatableStreamFactory<T, P> factory,
    this.pageSize = defaultPageSize,
    this._onDispose,
  }) {
    _subjectSubscription = parametersStream
        .scan<({P value, bool changed})?>(
          (previousValue, value, i) {
            if (i != 0 && previousValue?.value != value) {
              _pageIndex.add(0);

              return (value: value, changed: true);
            }

            return (value: value, changed: false);
          },
          null,
        )
        .doOnData((_) => _onLoadingChanged.add(true))
        .switchMap((parameter) => _loadPages(factory, parameter))
        .map(_mapPageResult)
        .doOnData((_) => _onLoadingChanged.add(false))
        .listen(
          _subject.add,
          onError: _subject.addError,
          onDone: _subject.close,
        );
  }

  PaginatableStream.simple({
    required PaginatableStreamFactory<T, P?> factory,
    this.pageSize = defaultPageSize,
  }) : _onDispose = null {
    _subjectSubscription = _loadPages(factory, null)
        .map(_mapPageResult)
        .doOnData((_) => _onLoadingChanged.add(false))
        .listen(
          _subject.add,
          onError: _subject.addError,
          onDone: _subject.close,
        );
  }

  Stream<_PageResult<T>> _loadPages(
    PaginatableStreamFactory<T, P> factory,
    ({P? value, bool changed})? parameter,
  ) {
    bool replaceItemsOnNextPage = parameter?.changed ?? false;

    return _pageIndex.doOnData((_) => _onLoadingChanged.add(true)).switchMap((
      pageIndex,
    ) {
      final replaceItems = replaceItemsOnNextPage;
      replaceItemsOnNextPage = false;

      return _loadPage(
        factory,
        pageIndex,
        parameter?.value,
        replaceItems: replaceItems,
      );
    });
  }

  Stream<_PageResult<T>> _loadPage(
    PaginatableStreamFactory<T, P> factory,
    int currentPageIndex,
    P? param, {
    required bool replaceItems,
  }) {
    return factory(
      PaginatableStreamRequest(
        cursor: currentPageIndex == 0
            ? null
            : currentItems.elementAtOrNull(currentPageIndex * pageSize - 1) ??
                  currentCursor,
        param: param,
        pageIndex: currentPageIndex,
        pageSize: pageSize,
      ),
    ).map(
      (response) => (
        pageIndex: currentPageIndex,
        response: response,
        replaceItems: replaceItems,
      ),
    );
  }

  PaginatableStreamData<T> _mapPageResult(_PageResult<T> newPageResult) {
    final currentPageIndex = newPageResult.pageIndex;
    final newItems = newPageResult.response.data;

    if (newPageResult.replaceItems) {
      return PaginatableStreamData<T>(
        items: newItems,
        cursor: newPageResult.response.cursor,
        totalCount: newPageResult.response.totalCount,
      );
    }

    final int start = currentPageIndex * pageSize;
    final int end = start + math.min(pageSize, currentItems.length);

    final List<T> combined = [...currentItems];
    if (start < currentItems.length) {
      combined.replaceRange(
        start,
        math.min(end, currentItems.length),
        newItems,
      );
    } else {
      combined.addAll(newItems);
    }

    return PaginatableStreamData<T>(
      items: combined.toList(),
      cursor: newPageResult.response.cursor,
      totalCount: newPageResult.response.totalCount,
    );
  }

  @override
  Future<void> listenToPage(int pageIndex) async {
    RangeError.checkNotNegative(pageIndex);

    if (isLoading) return;

    _pageIndex.add(pageIndex);
    _onLoadingChanged.add(true);
    await _onLoadingChanged.distinct().skip(1).firstWhere((e) => !e);
  }

  @override
  Stream<List<T>> asBroadcastStream({
    void Function(StreamSubscription<List<T>>)? onListen,
    void Function(StreamSubscription<List<T>>)? onCancel,
  }) => _subject
      .map((e) => e.items)
      .asBroadcastStream(onListen: onListen, onCancel: onCancel);

  @override
  StreamSubscription<List<T>> listen(
    void Function(List<T> value)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _subject
      .map((e) => e.items)
      .listen(
        onData,
        onError: onError,
        onDone: onDone,
        cancelOnError: cancelOnError,
      );

  @override
  Future<void> dispose() async {
    await _pageIndex.close();
    await _onLoadingChanged.close();
    await _subjectSubscription.cancel();
    await _subject.close();
    await _onDispose?.call();
  }
}

typedef _PageResult<T> = ({
  int pageIndex,
  PaginatableStreamResponse<T> response,
  bool replaceItems,
});

/// A base class that provides pagination functionality for streams of items.
///
/// This abstract class defines the core functionality needed to implement a paginated stream,
/// where data is loaded and listened to in batches (pages) as needed.
abstract class PaginatableStreamBase<T> extends Stream<List<T>> {
  int get pageSize;

  bool get hasMore;

  int get currentPageIndex;

  List<T> get currentItems;

  T? get currentCursor;

  int? get currentTotalCount;

  bool get isLoading;

  Stream<bool> get onLoadingChanged;

  Stream<int?> get totalCountStream;

  PaginatableStreamBase();

  Future<void> listenToPage(int pageIndex);

  Future<void> listenToNextPage() => listenToPage(currentPageIndex + 1);

  Future<void> dispose();
}

typedef PaginatableStreamFactory<T, P> =
    Stream<PaginatableStreamResponse<T>> Function(
      PaginatableStreamRequest<T, P>,
    );
