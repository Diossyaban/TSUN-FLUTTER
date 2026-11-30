class OfficeItem {
  const OfficeItem({required this.label, required this.count});

  final String label;
  final int count;

  factory OfficeItem.fromJson(Map<String, dynamic> json) => OfficeItem(
        label: (json['label'] ?? '').toString(),
        count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      );
}

class OfficeModule {
  const OfficeModule({
    required this.key,
    required this.title,
    required this.icon,
    required this.count,
    required this.items,
  });

  final String key;
  final String title;
  final String icon;
  final int count;
  final List<OfficeItem> items;

  factory OfficeModule.fromJson(Map<String, dynamic> json) => OfficeModule(
        key: (json['key'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        icon: (json['icon'] ?? 'office').toString(),
        count: json['count'] is num ? (json['count'] as num).toInt() : 0,
        items: json['items'] is List
            ? (json['items'] as List)
                .whereType<Map>()
                .map((e) => OfficeItem.fromJson(e.cast<String, dynamic>()))
                .toList()
            : const [],
      );
}
