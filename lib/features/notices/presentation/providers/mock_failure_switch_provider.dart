import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/config/app_environment.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/mock/mock_failure_switch.dart';

part 'mock_failure_switch_provider.g.dart';

/// The debug "fail next load / save" switch, or `null` when the app talks to
/// a real API (then the debug footer is hidden).
@Riverpod(keepAlive: true)
MockFailureSwitch? mockFailureSwitch(Ref ref) =>
    sl<AppEnvironment>().useMockApi ? sl<MockFailureSwitch>() : null;
