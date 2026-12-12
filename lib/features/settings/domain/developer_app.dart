import 'package:meta/meta.dart';

/// Otra app del mismo desarrollador, publicada en la tienda.
@immutable
class DeveloperApp {
  const new({
    required this.id,
    required this.name,
    required this.storeUrl,
    this.iconUrl,
  });

  /// Paquete (Android) o id numérico (App Store).
  final String id;
  final String name;
  final String storeUrl;
  final String? iconUrl;
}

/// Páginas de desarrollador en cada tienda.
abstract final class DeveloperLinks {
  static const playDeveloperId = 'cry.code';
  static const appStoreArtistId = '1822686926';

  static final Uri playPage = Uri.parse(
    'https://play.google.com/store/apps/developer?id=$playDeveloperId',
  );
  static final Uri appStorePage = Uri.parse(
    'https://apps.apple.com/ng/developer/cristhia-recalde/id$appStoreArtistId',
  );

  /// Stikazo no se lista a sí misma.
  static const selfIds = {'com.crycode.stikazo'};
  static const selfName = 'stikazo';
}
