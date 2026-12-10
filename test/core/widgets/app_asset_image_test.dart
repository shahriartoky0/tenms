import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/constants/app_assets.dart';
import 'package:tenms/core/theme/app_theme.dart';
import 'package:tenms/core/widgets/app_asset_image.dart';

import 'widget_test_helpers.dart';

void main() {
  testWidgets('a jpeg decodes at display size, not the source size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      wrapInApp(
        const AppAssetImage(
          AppAssets.illustrationCamera,
          width: 44,
          height: 44,
        ),
      ),
    );

    final provider = tester.widget<Image>(find.byType(Image)).image;
    expect(provider, isA<ResizeImage>());
    provider as ResizeImage;
    expect(provider.width, 132);
    expect(
      (provider.imageProvider as AssetImage).assetName,
      AppAssets.illustrationCamera,
    );
  });

  testWidgets('an unsupported file shows the fallback icon', (tester) async {
    await tester.pumpWidget(
      wrapInApp(const AppAssetImage('assets/docs/brief.pdf', width: 40)),
    );

    expect(find.byType(Image), findsNothing);
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, Icons.image_not_supported_outlined);
    expect(icon.size, 40);
  });

  testWidgets('a non-finite width does not crash the fallback', (tester) async {
    await tester.pumpWidget(
      wrapInApp(
        const SizedBox(
          width: 100,
          child: AppAssetImage('no-extension', width: double.infinity),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.widget<Icon>(find.byType(Icon)).size, isNull);
  });

  testWidgets('decorative unless given a label', (tester) async {
    await tester.pumpWidget(
      wrapInApp(const AppAssetImage(AppAssets.illustrationWarning, width: 40)),
    );
    expect(
      tester.widget<Image>(find.byType(Image)).excludeFromSemantics,
      isTrue,
    );
  });

  for (final (theme, dimmed) in [
    (AppTheme.dark, true),
    (AppTheme.light, false),
  ]) {
    testWidgets('dimInDark filters only in a dark theme (dark: $dimmed)', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapInApp(
          const AppAssetImage(
            AppAssets.illustrationWarning,
            width: 40,
            dimInDark: true,
          ),
          theme: theme,
        ),
      );
      expect(
        find.byType(ColorFiltered),
        dimmed ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('without dimInDark a dark theme leaves the image alone', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapInApp(
        const AppAssetImage(AppAssets.appLogo, width: 40),
        theme: AppTheme.dark,
      ),
    );
    expect(find.byType(ColorFiltered), findsNothing);
  });
}
