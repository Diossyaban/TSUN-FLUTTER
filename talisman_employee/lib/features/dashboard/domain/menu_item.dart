/// One row of the Executive Menu grid (§7.2 `sp_get_user_menus_by_email`).
class MenuItem {
  const MenuItem({
    required this.menuName,
    this.icon = '',
    this.link = '',
    this.route,
  });

  final String menuName;
  final String icon;
  final String link;

  /// Client-side route resolver result; null means "menu belum tersedia" (G8).
  final String? route;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final name = (json['menuName'] ?? json['menu_name'] ?? json['name'] ?? '')
        .toString();
    final link = (json['link'] ?? '').toString();
    return MenuItem(
      menuName: name.isEmpty ? 'Menu' : name,
      icon: (json['icon'] ?? '').toString(),
      link: link,
      route: json['route'] == null
          ? MenuRouteResolver.resolve(link: link)
          : json['route'].toString(),
    );
  }
}

/// G8 mitigation: legacy PHP links are mapped to the Flutter routes that
/// actually exist. Anything else stays null and gets a graceful message.
abstract final class MenuRouteResolver {
  static const Map<String, String> _routes = {
    'menu_marketing.php': '/marketing',
    'activity.php': '/marketing/activities',
    'absen.php': '/attendance',
    'absen_marketing.php': '/attendance/marketing',
    'absen_history.php': '/attendance/history',
    'camera_qr.php': '/scan',
    'profile.php': '/profile',
    'location.php': '/location',
    't-office.php': '/office',
    'dashboard.php': '/dashboard',
  };

  static String? resolve({required String link}) {
    if (link.isEmpty) return null;
    final clean = link.split('?').first.trim();
    return _routes[clean];
  }
}

/// Fallback list used when `GET /menus` fails (§4.3).
const List<MenuItem> kFallbackMenus = [
  MenuItem(
    menuName: 'e-Marketing',
    link: 'menu_marketing.php',
    route: '/marketing',
  ),
  MenuItem(
    menuName: 'e-Human Capital',
    link: 'absen_history.php',
    route: '/attendance/history',
  ),
  MenuItem(menuName: 'e-Placement & Servicing', link: 'reimbursement.php'),
  MenuItem(
    menuName: 'e-General Affairs',
    link: 'absen_history.php',
    route: '/attendance/history',
  ),
  MenuItem(menuName: 'e-Risk Management', link: 'profile.php', route: '/profile'),
  MenuItem(menuName: 'e-Internal Audit', link: 'camera_qr.php', route: '/scan'),
];
