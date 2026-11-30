import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/menu_item.dart';

class MenusResult {
  const MenusResult({required this.items, this.fromFallback = false});

  final List<MenuItem> items;
  final bool fromFallback;
}

class DashboardRepository {
  DashboardRepository(this._api);

  final ApiClient _api;

  /// `GET /menus` — on failure the six legacy items are shown (§4.3).
  Future<MenusResult> fetchMenus() async {
    try {
      final response = await _api.get('/menus');
      final raw = unwrap(response);
      final list = raw is List
          ? raw
              .whereType<Map>()
              .map((e) => MenuItem.fromJson(e.cast<String, dynamic>()))
              .toList()
          : <MenuItem>[];
      if (list.isEmpty) {
        return const MenusResult(items: kFallbackMenus, fromFallback: true);
      }
      return MenusResult(items: list);
    } on ApiException {
      return const MenusResult(items: kFallbackMenus, fromFallback: true);
    }
  }
}

/// Static network strip. Logos that do not exist in the legacy asset folder
/// (`IBN-Logo.png`, `wing-logo-green.png`) fall back to an initials chip.
class NetworkPartner {
  const NetworkPartner(this.name, this.asset, {this.rating = ''});

  final String name;
  final String? asset;
  final String rating;
}

const List<NetworkPartner> kGlobalNetworks = [
  NetworkPartner('Aesis', 'assets/images/networks/aesis.png'),
  NetworkPartner('International Broker Network', null),
  NetworkPartner('GBN', 'assets/images/networks/gbn.jpg'),
  NetworkPartner('TrustRC', 'assets/images/networks/trc.png'),
  NetworkPartner('UNIBA', 'assets/images/networks/uniba.jpg'),
  NetworkPartner('WBN', 'assets/images/networks/wbn.png'),
  NetworkPartner('WING', null),
];

class SocialLink {
  const SocialLink(this.label, this.asset, this.url);

  final String label;
  final String asset;
  final String url;
}

const List<SocialLink> kSocialLinks = [
  SocialLink(
    'Facebook',
    'assets/images/social/facebook.png',
    'https://www.facebook.com/talismanbrokers',
  ),
  SocialLink(
    'Instagram',
    'assets/images/social/instagram.jpg',
    'https://www.instagram.com/talismanbrokers',
  ),
  SocialLink(
    'LinkedIn',
    'assets/images/social/linkedin.png',
    'https://www.linkedin.com/company/pt-talisman-insurance-brokers',
  ),
];
