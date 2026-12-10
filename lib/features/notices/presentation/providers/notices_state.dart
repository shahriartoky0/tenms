import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notices_state.freezed.dart';

/// What the notices screen shows once loaded.
@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    /// The server's clock at the last load; "2 h ago" is measured from it.
    required DateTime serverTime,
    required List<Notice> notices,

    /// "Mark all read" is saving — the button is disabled meanwhile.
    @Default(false) bool markingAll,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((n) => !n.isRead).length;
}
