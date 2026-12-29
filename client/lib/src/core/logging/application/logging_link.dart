import 'dart:async';
import 'dart:developer' as dev;

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:flutter/foundation.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class LoggingLink extends Link {
  final LoggingService loggingService;

  const LoggingLink(this.loggingService);

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    unawaited(
      loggingService.fine(
        LogRecord(
          moduleName: 'Link',
          eventName: 'request',
          data: {
            'type': request.type.name,
            'operationName': request.operation.operationName,
            'variableNames': [...request.variables.keys],
          },
        ),
      ),
    );
    if (kDebugMode) {
      dev.log(request.toString());
    }

    if (forward == null) {
      throw StateError('LoggingLink must be followed by a terminating link');
    }

    return forward(request);
  }
}
