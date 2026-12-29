import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

abstract final class TypeChecks {
  static bool isOrExtends(DartType? type, String className) =>
      type is InterfaceType && isElementOrExtends(type.element, className);

  static bool isElementOrExtends(InterfaceElement? element, String className) =>
      element != null &&
      (element.name == className ||
          element.allSupertypes.any(
            (supertype) => supertype.element.name == className,
          ));
}
