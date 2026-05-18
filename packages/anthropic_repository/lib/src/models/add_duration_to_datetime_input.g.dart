// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_duration_to_datetime_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddDurationToDatetimeInput _$AddDurationToDatetimeInputFromJson(
  Map<String, dynamic> json,
) => AddDurationToDatetimeInput(
  datetime: json['datetime'] as String?,
  days: (json['days'] as num?)?.toInt() ?? 0,
  hours: (json['hours'] as num?)?.toInt() ?? 0,
  minutes: (json['minutes'] as num?)?.toInt() ?? 0,
  seconds: (json['seconds'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$AddDurationToDatetimeInputToJson(
  AddDurationToDatetimeInput instance,
) => <String, dynamic>{
  'datetime': instance.datetime,
  'days': instance.days,
  'hours': instance.hours,
  'minutes': instance.minutes,
  'seconds': instance.seconds,
};
