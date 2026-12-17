import 'package:freezed_annotation/freezed_annotation.dart';

const coreEnum = JsonEnum(valueField: 'wireName');

const coreModel = Freezed(copyWith: false);

const coreFromJson = JsonSerializable(
  createToJson: false,
  fieldRename: FieldRename.snake,
);

const coreFromAndToJson = JsonSerializable(fieldRename: FieldRename.snake);
