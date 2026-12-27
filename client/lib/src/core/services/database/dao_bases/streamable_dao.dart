import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/shared_count_subscription.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/graphql_visitors/subscription_to_query_converter.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_filters.dart';
import 'package:church_admin/src/features/advanced_search/utils/enabled_order_bys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';

mixin StreamableDAO<T extends ViewableWithID> on DAOBase<T> {
  StreamAllConfig<T> get baseStreamAllConfig;

  StreamCountConfig<T>? get baseStreamCountConfig => null;

  @protected
  StreamSingleByIdConfig<T> get baseStreamSingleByIdConfig;

  PaginatableStreamBase<T> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) {
    return streamAllWithConfig(
      streamAllConfig: baseStreamAllConfig,
      streamCountConfig: baseStreamCountConfig,
      searchQuery: searchQuery,
      where: where,
      orderBy: orderBy,
      secondLineField: secondLineField,
    );
  }

  Future<List<T>> query({
    bool onlineFirst = false,
    String? searchQuery,
    List<Filter>? where,
    List<OrderBy>? orderBy,
    int? limit,
  }) async {
    final streamAllConfig = baseStreamAllConfig;
    final pageSize = limit ?? PaginatableStream.defaultPageSize;
    final parameters = StreamableDAOParameters<T>(
      search: searchQuery,
      where: where?.whereEnabled(),
      orderBy: orderBy?.whereEnabled(),
    );
    final request = PaginatableStreamRequest<T, StreamableDAOParameters<T>?>(
      pageIndex: 0,
      pageSize: pageSize,
      param: parameters,
    );

    final response = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: SubscriptionToQueryConverter.convert(
          transformDocument(streamAllConfig.document, parameters: parameters),
        ),
        operationName: streamAllConfig.effectiveOperationName,
        variables: _getEffectiveStreamAllVars(streamAllConfig, request),
        parserFn:
            streamAllConfig.parserFn ??
            ((data) => db.parser.parsePage(data, fromJson, pageSize: pageSize)),
      ),
      onlineFirst: onlineFirst,
    );

    return response.data;
  }

  Stream<T?> streamSingleById({
    required String id,
  }) {
    return streamSingleByIdWithConfig(
      id: id,
      streamSingleByIdConfig: baseStreamSingleByIdConfig,
    );
  }

  PaginatableStreamBase<T> streamAllWithConfig({
    required StreamAllConfig<T> streamAllConfig,
    StreamCountConfig<T>? streamCountConfig,
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
    int? overrideTotalLimit,
  }) {
    final shareableParametersStream = Rx.combineLatest4(
      searchQuery ?? Stream.value(null),
      where ?? Stream.value(null),
      orderBy ?? Stream.value(null),
      secondLineField ?? Stream.value(null),
      (search, where, orderBy, secondLineField) => StreamableDAOParameters<T>(
        search: search,
        where: where?.whereEnabled(),
        orderBy: orderBy?.whereEnabled(),
        secondLineField: switch (secondLineField) {
          final field? when field.isEnabled => field,
          _ => null,
        },
      ),
    ).shareValue();

    final countSubscription = switch (streamCountConfig) {
      final config? => SharedCountSubscription(
        (where) => _subscribeToCount(config, where, overrideTotalLimit),
      ),
      null => null,
    };

    return PaginatableStream(
      pageSize: overrideTotalLimit ?? PaginatableStream.defaultPageSize,
      parametersStream: shareableParametersStream,
      factory: (request) => _streamAllFactory(
        streamAllConfig,
        countSubscription?.reuseOrReopenCountsFor(request.param?.where) ??
            Stream.value(null),
        request,
      ),
      onDispose: countSubscription?.cancel,
    );
  }

  Stream<int?> _subscribeToCount(
    StreamCountConfig<T> streamCountConfig,
    List<Filter>? where,
    int? overrideTotalLimit,
  ) {
    return graphQLClient.subscribeAndReturnParsed(
      streamCountConfig.operationOptions ??
          SubscriptionOptions(
            document: transformDocument(streamCountConfig.document),
            operationName: streamCountConfig.effectiveOperationName,
            variables:
                streamCountConfig.variables ??
                {
                  'where': where?.map((o) => o.queryToJson()).toList() ?? [],
                  'limit': overrideTotalLimit,
                },
            parserFn: streamCountConfig.parserFn ?? db.parser.countParser,
          ),
    );
  }

  Stream<PaginatableStreamResponse<T>> _streamAllFactory(
    StreamAllConfig<T> streamAllConfig,
    Stream<int?> countStream,
    PaginatableStreamRequest<T, StreamableDAOParameters<T>?> request,
  ) {
    return Rx.combineLatest2(
      graphQLClient.subscribeAndReturnParsed(
        streamAllConfig.operationOptions ??
            SubscriptionOptions(
              document: transformDocument(
                streamAllConfig.document,
                parameters: request.param,
              ),
              operationName: streamAllConfig.effectiveOperationName,
              variables: _getEffectiveStreamAllVars(streamAllConfig, request),
              parserFn:
                  streamAllConfig.parserFn ??
                  ((data) => db.parser.parsePage(
                    data,
                    fromJson,
                    pageSize: request.pageSize,
                  )),
            ),
      ),
      countStream,
      (data, count) => PaginatableStreamResponse<T>(
        data: data.data,
        cursor: data.cursor,
        totalCount: count ?? data.totalCount,
      ),
    );
  }

  Json _getEffectiveStreamAllVars(
    StreamAllConfig<T> streamAllConfig,
    PaginatableStreamRequest<T, StreamableDAOParameters<T>?> request,
  ) {
    return streamAllConfig.variables ??
        streamAllConfig.transformRequest?.call(request) ??
        db.varsTransformer.transformrequestForPagination<T>(request);
  }

  Stream<T?> streamSingleByIdWithConfig({
    required String id,
    required StreamSingleByIdConfig<T> streamSingleByIdConfig,
  }) {
    return graphQLClient
        .subscribe(
          streamSingleByIdConfig.operationOptions ??
              SubscriptionOptions(
                document: transformDocument(streamSingleByIdConfig.document),
                operationName: streamSingleByIdConfig.effectiveOperationName,
                variables:
                    streamSingleByIdConfig.variables ??
                    streamSingleByIdConfig.varsConstructor?.call(
                      id: id.toUuid(),
                    ) ??
                    {},
                parserFn:
                    streamSingleByIdConfig.parserFn ??
                    ((data) => db.parser.parseSingleOrNull(data, fromJson)),
              ),
        )
        .map((p) => p.parsedData);
  }
}
