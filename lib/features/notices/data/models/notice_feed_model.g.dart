// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_feed_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeFeedModel _$NoticeFeedModelFromJson(Map<String, dynamic> json) =>
    _NoticeFeedModel(
      serverTime: DateTime.parse(json['server_time'] as String),
      notices: (json['notices'] as List<dynamic>)
          .map((e) => NoticeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NoticeFeedModelToJson(_NoticeFeedModel instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime.toIso8601String(),
      'notices': instance.notices,
    };
