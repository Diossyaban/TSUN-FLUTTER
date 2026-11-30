/// Keyword → 3D asset mapping kept verbatim from `dashboard.php` (§7.3).
abstract final class MenuIcons {
  static const Map<String, String> keywords = {
    'marketing': 'combo-chart.png',
    'sales': 'briefcase.png',
    'client': 'goal.png',
    'human': 'conference-call.png',
    'hc': 'name-tag.png',
    'absen': 'calendar.png',
    'attendance': 'alarm-clock.png',
    'leave': 'airplane-take-off.png',
    'cuti': 'beach.png',
    'placement': 'handshake.png',
    'servicing': 'headset.png',
    'claim': 'security-checked.png',
    'mail': 'document.png',
    'reimburse': 'wallet.png',
    'finance': 'money-bag.png',
    'office': 'office.png',
    'ga': 'layers.png',
    'library': 'laptop.png',
    'risk': 'shield.png',
    'compliance': 'scales.png',
    'audit': 'search.png',
    'qr': 'qr-code.png',
    'scan': 'camera.png',
    'profile': 'user-male-circle.png',
    'report': 'pie-chart.png',
    'dashboard': 'server.png',
    'helpdesk': 'headset.png',
    'support': 'headset.png',
  };

  /// Returns the asset path for a menu label, or null when the label matches
  /// nothing (the caller then renders the `fa-gem` fallback).
  static String? assetFor(String label) {
    final lower = label.toLowerCase();
    for (final entry in keywords.entries) {
      if (lower.contains(entry.key)) {
        return 'assets/images/menu/${entry.value}';
      }
    }
    return null;
  }
}
