import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';

extension CoreApiExceptionUserMessage on CoreApiException {
  String get userMessage => switch (this) {
    CoreNetworkException() => 'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.',
    CoreUnauthenticatedException() ||
    CoreTokenExpiredException() => 'الجلسة انتهت، جرّب تسجّل دخول تاني.',
    CoreUserNotProvisionedException() => 'حسابك لسه بيتجهز في النوتة الروحية.',
    CoreForbiddenException() => 'ليست لديك صلاحية لتنفيذ العملية دي.',
    CoreFeatureDisabledException() => 'الميزة دي مش مفعّلة حالياً.',
    CoreNotFoundException() => 'العنصر المطلوب مش موجود.',
    CorePersonNotSyncedException() => 'لسه بيتجهز، جرّب بعدين.',
    CoreConflictException() => 'العملية اتنفذت قبل كده أو فيها تعارض.',
    CoreValidationException() =>
      'البيانات المدخلة غير صحيحة، راجعها وجرّب تاني.',
    CoreRateLimitedException(:final retryAfterSeconds) =>
      'وصلت للحد المسموح، جرّب تاني بعد ${retryAfterSeconds.inArabicDigits} ثانية.',
    CoreServerException(requestId: final requestId?) =>
      'حصلت مشكلة، جرّب تاني بعد شوية. رقم الطلب: $requestId',
    CoreServerException() => 'حصلت مشكلة، جرّب تاني بعد شوية.',
  };
}
