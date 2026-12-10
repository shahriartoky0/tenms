import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/constants/app_assets.dart';
import 'package:tenms/core/widgets/app_logo.dart';

import 'widget_test_helpers.dart';

void main() {
  testWidgets('renders the brand logo asset at the given size', (tester) async {
    await tester.pumpWidget(wrapInApp(const AppLogo(size: 48)));

    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as ResizeImage).imageProvider, isA<AssetImage>());
    expect(
      ((image.image as ResizeImage).imageProvider as AssetImage).assetName,
      AppAssets.appLogo,
    );
    expect(tester.getSize(find.byType(AppLogo)), const Size(48, 48));
  });

  testWidgets('is exposed to screen readers as one labelled image', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(wrapInApp(const AppLogo()));

    expect(
      tester.getSemantics(find.byType(AppLogo)),
      matchesSemantics(isImage: true, label: 'app.title'),
    );
    handle.dispose();
  });
}
