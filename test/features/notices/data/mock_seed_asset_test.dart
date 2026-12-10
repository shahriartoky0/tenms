import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/constants/app_assets.dart';
import 'package:tenms/features/notices/data/models/notice_feed_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The mock API reads its seed from the asset bundle; an undeclared asset
  // makes every load fail at runtime while file-based tests still pass.
  test('the mock seed is a declared asset and parses', () async {
    final raw = await rootBundle.loadString(AppAssets.mockNotices);
    final feed = NoticeFeedModel.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    expect(feed.notices, hasLength(12));
  });
}
