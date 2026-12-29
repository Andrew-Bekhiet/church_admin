import 'dart:async';
import 'dart:math';

import 'package:church_admin/src/core/application/disposable_periodic_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/utils/list_max_frequency_or_null.dart';
import 'package:church_admin/src/core/utils/searchable_text.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:rxdart/rxdart.dart';

class ViewableObjectListController<T extends Viewable> {
  static const int _recentPageRequestsWindow = 50;

  final PaginatableStreamBase<T> _objectsPaginatableStream;

  final Stream<String?>? filterStream;

  final BehaviorSubject<List<T>> _itemsSubject = BehaviorSubject<List<T>>();
  late final StreamSubscription<List<T>> _itemsSubjectSubscription;

  final BehaviorSubject<int> _loadPageThrottler = BehaviorSubject.seeded(0);
  late final StreamSubscription<int> _loadPageThrottlerListener;
  final DisposablePeriodicStream _loadPageThrottlerTimer =
      DisposablePeriodicStream(const Duration(seconds: 1, milliseconds: 450));

  ValueStream<List<T>> get filteredObjectsStream => _itemsSubject.stream;

  Stream<bool> get onLoadingChanged =>
      _objectsPaginatableStream.onLoadingChanged;

  Stream<int?> get totalCountStream =>
      _objectsPaginatableStream.totalCountStream;

  List<T>? get currentFilteredObjectsOrNull => _itemsSubject.valueOrNull;

  int? get currentTotalCount => _objectsPaginatableStream.currentTotalCount;

  bool get hasMore => _objectsPaginatableStream.hasMore;

  bool get isLoading => _objectsPaginatableStream.isLoading;

  ViewableObjectListController({
    required PaginatableStreamBase<T> objectsPaginatableStream,
    this.filterStream,
  }) : _objectsPaginatableStream = objectsPaginatableStream {
    _itemsSubjectSubscription = switch (filterStream) {
      null => _objectsPaginatableStream.listen(
        _itemsSubject.add,
        onError: _itemsSubject.addError,
        onDone: _itemsSubject.close,
      ),
      final searchStream =>
        _objectsPaginatableStream
            .switchMap(
              (objects) => searchStream
                  .distinct(
                    (previous, next) => (previous ?? '') == (next ?? ''),
                  )
                  .map(
                    (search) => objects
                        .where(
                          (object) => object.name.withPlainAlef.contains(
                            (search ?? '').withPlainAlef,
                          ),
                        )
                        .toList(),
                  ),
            )
            .listen(
              _itemsSubject.add,
              onError: _itemsSubject.addError,
              onDone: _itemsSubject.close,
            ),
    };

    _loadPageThrottlerListener = _loadPageThrottler
        .buffer(_loadPageThrottlerTimer)
        .map(
          (b) => b
              .skip(max(b.length - _recentPageRequestsWindow, 0))
              .toList(growable: false)
              .maxFrequencyOrNull,
        )
        .whereType<int>()
        .where(
          (i) =>
              objectsPaginatableStream.currentPageIndex != i &&
              !objectsPaginatableStream.isLoading,
        )
        .listen(objectsPaginatableStream.listenToPage);
  }

  Future<void> listenToNextPage() async {
    await _objectsPaginatableStream.listenToNextPage();
  }

  Future<void> itemVisibleAt(int index) async {
    _loadPageThrottler.add(
      defaultOffsetFromIndex(_objectsPaginatableStream.pageSize, index),
    );
  }

  Future<void> dispose() async {
    await _loadPageThrottlerTimer.cancel();

    await Future.wait([
      _loadPageThrottler.close(),
      _loadPageThrottlerListener.cancel(),
      _objectsPaginatableStream.dispose(),
    ]);

    await _itemsSubjectSubscription.cancel();
    await _itemsSubject.close();
  }
}

int defaultOffsetFromIndex(int limit, int index) => (index / limit).floor();
