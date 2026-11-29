import 'package:flutter_test/flutter_test.dart';
import 'package:stickers/src/updater/update_models.dart';
import 'package:stickers/src/updater/version.dart';

void main() {
  test('versions are compared numerically', () {
    expect(compareVersions('0.2.0', '0.1.9'), greaterThan(0));
    expect(compareVersions('v0.2.0', '0.2.0'), 0);
    expect(compareVersions('1.0.0+3', '1.0.0'), 0);
    expect(isNewerVersion('v0.3.1', '0.3.0'), isTrue);
  });

  test('parses GitHub releases and builds a cumulative update', () {
    final releases = parseReleases([
      {
        'tag_name': 'v0.3.0',
        'body': 'Third release',
        'prerelease': false,
        'assets': [
          {
            'name': 'app-arm64-v8a-release.apk',
            'browser_download_url': 'https://example.com/app-arm64.apk',
            'size': 22000000,
            'digest': 'sha256:${'a' * 64}',
          },
        ],
      },
      {
        'tag_name': 'v0.2.0',
        'body': 'Second release',
        'prerelease': false,
        'assets': [
          {
            'name': 'app-universal-release.apk',
            'browser_download_url': 'https://example.com/app-universal.apk',
          },
        ],
      },
      {
        'tag_name': 'v0.1.0',
        'body': 'Installed release',
        'prerelease': false,
        'assets': const [],
      },
    ]);

    final update = buildAvailableUpdate(
      currentVersion: '0.1.0',
      abi: 'arm64-v8a',
      releases: releases,
    );

    expect(update, isNotNull);
    expect(update!.latest.version, '0.3.0');
    expect(
        update.releases.map((release) => release.version), ['0.2.0', '0.3.0']);
    expect(update.changelog, contains('Second release'));
    expect(update.changelog, contains('Third release'));
    expect(update.asset?.name, 'app-arm64-v8a-release.apk');
    expect(update.asset?.sha256, 'a' * 64);
  });

  test('parses a custom manifest and falls back to a universal APK', () {
    final releases = parseReleases({
      'releases': [
        {
          'version': '0.4.0',
          'notes': 'Custom release',
          'assets': [
            {
              'name': 'stickeratelier-universal.apk',
              'url': 'https://example.com/universal.apk',
              'abi': 'universal',
              'sha256': 'b' * 64,
              'size': 60000000,
            },
          ],
        },
      ],
    });

    final update = buildAvailableUpdate(
      currentVersion: '0.1.0',
      abi: 'arm64-v8a',
      releases: releases,
    );

    expect(update, isNotNull);
    expect(update!.asset?.abi, 'universal');
    expect(update.asset?.sha256, 'b' * 64);
  });

  test('skips prereleases and releases newer than the installed version', () {
    final releases = parseReleases([
      {'tag_name': 'v0.2.0', 'body': 'Prerelease', 'prerelease': true},
      {'tag_name': 'v0.1.0', 'body': 'Current', 'prerelease': false},
    ]);

    expect(
      buildAvailableUpdate(
        currentVersion: '0.1.0',
        abi: 'arm64-v8a',
        releases: releases,
      ),
      isNull,
    );
  });

  test('parses a single latest-release object', () {
    final releases = parseReleases({
      'tag_name': 'v0.5.0',
      'body': 'Latest only',
      'assets': [
        {
          'name': 'app-arm64-v8a-release.apk',
          'browser_download_url': 'https://example.com/app.apk',
        },
      ],
    });

    expect(releases, hasLength(1));
    expect(releases.single.version, '0.5.0');
  });

  test('an empty release list means there is nothing to update', () {
    expect(
      buildAvailableUpdate(
        currentVersion: '0.2.0',
        abi: 'arm64-v8a',
        releases: const [],
      ),
      isNull,
    );
  });

  test('infers ABI from asset names', () {
    expect(inferAbi('app-arm64-v8a-release.apk'), 'arm64-v8a');
    expect(inferAbi('app-armeabi-v7a-release.apk'), 'armeabi-v7a');
    expect(inferAbi('app-x86_64-release.apk'), 'x86_64');
    expect(inferAbi('app-release.apk'), 'universal');
  });
}
