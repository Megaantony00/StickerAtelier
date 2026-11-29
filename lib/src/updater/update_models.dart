import 'version.dart';

class UpdateAsset {
  const UpdateAsset({
    required this.name,
    required this.url,
    this.sha256,
    this.size,
    this.abi,
    this.platform,
  });

  final String name;
  final String url;
  final String? sha256;
  final int? size;
  final String? abi;
  final String? platform;

  UpdateAsset withSha256(String value) => UpdateAsset(
        name: name,
        url: url,
        sha256: value,
        size: size,
        abi: abi,
        platform: platform,
      );

  bool get isAndroid =>
      (platform == null || platform == 'android') &&
      name.toLowerCase().endsWith('.apk');
}

class AppRelease {
  const AppRelease({
    required this.version,
    required this.notes,
    required this.assets,
    this.publishedAt,
    this.prerelease = false,
  });

  final String version;
  final String notes;
  final List<UpdateAsset> assets;
  final DateTime? publishedAt;
  final bool prerelease;
}

class AvailableUpdate {
  const AvailableUpdate({
    required this.releases,
    required this.latest,
    required this.asset,
    this.checksumAsset,
  });

  final List<AppRelease> releases;
  final AppRelease latest;
  final UpdateAsset? asset;
  final UpdateAsset? checksumAsset;

  String get changelog => releases
      .map((release) => '${release.version}\n${release.notes}'.trim())
      .join('\n\n');
}

List<AppRelease> parseReleases(dynamic json) {
  if (json is List) {
    return json
        .whereType<Map>()
        .map((item) => _parseGithubRelease(Map<String, dynamic>.from(item)))
        .whereType<AppRelease>()
        .toList();
  }
  if (json is Map) {
    final map = Map<String, dynamic>.from(json);
    final releases = map['releases'];
    if (releases is List) {
      return releases
          .whereType<Map>()
          .map((item) => _parseCustomRelease(Map<String, dynamic>.from(item)))
          .whereType<AppRelease>()
          .toList();
    }
    if (map.containsKey('tag_name') || map.containsKey('version')) {
      final release = map.containsKey('tag_name')
          ? _parseGithubRelease(map)
          : _parseCustomRelease(map);
      return release == null ? const [] : [release];
    }
  }
  return const [];
}

AppRelease? _parseGithubRelease(Map<String, dynamic> json) {
  if (json['draft'] == true) return null;
  final tag = (json['tag_name'] ?? json['name'] ?? '').toString();
  if (tag.trim().isEmpty) return null;
  final assets = <UpdateAsset>[];
  final rawAssets = json['assets'];
  if (rawAssets is List) {
    for (final raw in rawAssets.whereType<Map>()) {
      final asset = Map<String, dynamic>.from(raw);
      final name = (asset['name'] ?? '').toString();
      final url =
          (asset['browser_download_url'] ?? asset['url'] ?? '').toString();
      if (name.isEmpty || url.isEmpty) continue;
      final digest = asset['digest']?.toString();
      final sha256 = digest != null && digest.startsWith('sha256:')
          ? digest.substring('sha256:'.length)
          : asset['sha256']?.toString();
      assets.add(
        UpdateAsset(
          name: name,
          url: url,
          sha256: _normalizeSha256(sha256),
          size: _asInt(asset['size']),
          abi: inferAbi(name),
          platform: 'android',
        ),
      );
    }
  }
  return AppRelease(
    version: _normalizeVersion(tag),
    notes: (json['body'] ?? '').toString(),
    assets: assets,
    publishedAt: _parseDate(json['published_at']),
    prerelease: json['prerelease'] == true,
  );
}

AppRelease? _parseCustomRelease(Map<String, dynamic> json) {
  final version = (json['version'] ?? json['tag_name'] ?? '').toString();
  if (version.trim().isEmpty) return null;
  final assets = <UpdateAsset>[];
  final rawAssets = json['assets'];
  if (rawAssets is List) {
    for (final raw in rawAssets.whereType<Map>()) {
      final asset = Map<String, dynamic>.from(raw);
      final name = (asset['name'] ?? '').toString();
      final url =
          (asset['url'] ?? asset['browser_download_url'] ?? '').toString();
      if (name.isEmpty || url.isEmpty) continue;
      final platform = asset['platform']?.toString().toLowerCase();
      final assetAbi = asset['abi']?.toString() ?? inferAbi(name);
      assets.add(
        UpdateAsset(
          name: name,
          url: url,
          sha256: _normalizeSha256(asset['sha256']?.toString()),
          size: _asInt(asset['size']),
          abi: assetAbi,
          platform: platform,
        ),
      );
    }
  }
  return AppRelease(
    version: _normalizeVersion(version),
    notes: (json['notes'] ?? json['body'] ?? '').toString(),
    assets: assets,
    publishedAt: _parseDate(json['published_at']),
    prerelease: json['prerelease'] == true,
  );
}

AvailableUpdate? buildAvailableUpdate({
  required String currentVersion,
  required String abi,
  required List<AppRelease> releases,
}) {
  final installed = AppVersion.parse(currentVersion);
  final newer = releases
      .where((release) =>
          !release.prerelease &&
          AppVersion.parse(release.version).compareTo(installed) > 0)
      .toList()
    ..sort((a, b) => compareVersions(a.version, b.version));
  if (newer.isEmpty) return null;

  final latest = newer.last;
  final asset = selectAsset(latest, abi);
  final checksumAsset = _findChecksumAsset(latest);
  return AvailableUpdate(
    releases: newer,
    latest: latest,
    asset: asset,
    checksumAsset: checksumAsset,
  );
}

UpdateAsset? selectAsset(AppRelease release, String abi) {
  final androidAssets =
      release.assets.where((asset) => asset.isAndroid).toList();
  if (androidAssets.isEmpty) return null;
  for (final asset in androidAssets) {
    if (asset.abi == abi) return asset;
  }
  for (final asset in androidAssets) {
    if (asset.abi == 'universal') return asset;
  }
  return null;
}

UpdateAsset? _findChecksumAsset(AppRelease release) {
  for (final asset in release.assets) {
    final name = asset.name.toLowerCase();
    if (name == 'sha256sums.txt' ||
        name == 'checksums.txt' ||
        name.endsWith('.sha256')) {
      return asset;
    }
  }
  return null;
}

String inferAbi(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('arm64-v8a')) return 'arm64-v8a';
  if (lower.contains('armeabi-v7a')) return 'armeabi-v7a';
  if (lower.contains('x86_64')) return 'x86_64';
  return 'universal';
}

String _normalizeVersion(String version) =>
    version.trim().replaceFirst(RegExp(r'^[vV]'), '');

String? _normalizeSha256(String? value) {
  if (value == null) return null;
  final trimmed = value.trim().toLowerCase();
  if (trimmed.isEmpty) return null;
  return trimmed.startsWith('sha256:')
      ? trimmed.substring('sha256:'.length)
      : trimmed;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
