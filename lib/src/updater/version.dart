class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  factory AppVersion.parse(String input) {
    final cleaned = input.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final core = cleaned.split('+').first.split('-').first;
    final parts = core.split('.');
    int part(int index) {
      if (index >= parts.length) return 0;
      return int.tryParse(parts[index]) ?? 0;
    }

    return AppVersion(part(0), part(1), part(2));
  }

  @override
  int compareTo(AppVersion other) {
    final majorDiff = major.compareTo(other.major);
    if (majorDiff != 0) return majorDiff;
    final minorDiff = minor.compareTo(other.minor);
    if (minorDiff != 0) return minorDiff;
    return patch.compareTo(other.patch);
  }

  @override
  String toString() => '$major.$minor.$patch';
}

int compareVersions(String a, String b) =>
    AppVersion.parse(a).compareTo(AppVersion.parse(b));

bool isNewerVersion(String candidate, String installed) =>
    compareVersions(candidate, installed) > 0;
