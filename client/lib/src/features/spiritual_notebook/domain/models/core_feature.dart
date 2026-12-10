import 'package:json_annotation/json_annotation.dart';

/// A feature the Core can switch off for a church, a stage or a service; a
/// profile's `features` lists the ones on for it, and the Core refuses a call
/// to one that is off.
@JsonEnum(valueField: 'wireName')
enum CoreFeature {
  notebook('notebook'),
  library('library');

  final String wireName;

  const CoreFeature(this.wireName);
}
