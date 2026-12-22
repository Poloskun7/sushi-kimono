import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/generated/app_localizations.dart';
import '../account/legal_document.dart';
import '../core/ui/kimono_page.dart';
import '../core/ui/kimono_panel.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return KimonoPage(
      maxWidth: 620,
      children: [
        KimonoPageHeading(title: strings.more),
        const SizedBox(height: 16),
        KimonoPanel(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(strings.account),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.goNamed('account'),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on_outlined),
                title: Text(strings.contacts),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.goNamed('contacts'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(strings.documents, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        KimonoPanel(
          child: Column(
            children: [
              for (final (index, document) in LegalDocument.values.indexed) ...[
                if (index > 0) const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: Text(document.title(strings)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => document.open(context),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  static const _phone = '+37441321233';
  static final _map = Uri.https('yandex.com', '/maps/', {
    'rtext': '~40.155917,44.519954',
    'rtt': 'auto',
  });
  static final _attribution = Uri.https('www.openstreetmap.org', '/copyright');
  static const _location = LatLng(40.155917, 44.519954);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return KimonoPage(
      maxWidth: 620,
      children: [
        KimonoPageHeading(
          title: strings.contacts,
          backLabel: strings.back,
          onBack: () => context.goNamed('more'),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            height: 230,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _location,
                initialZoom: 16,
                minZoom: 13,
                maxZoom: 19,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'sushi-kimono',
                  panBuffer: 0,
                ),
                const MarkerLayer(
                  markers: [
                    Marker(
                      point: _location,
                      width: 42,
                      height: 42,
                      alignment: Alignment.topCenter,
                      child: Icon(
                        Icons.location_on,
                        size: 42,
                        color: Color(0xFFAF381D),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: const Color(0xFF171815),
                    ),
                    onPressed: () => _open(context, _attribution),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        shadows: [Shadow(color: Colors.white, blurRadius: 5)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        KimonoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined),
              const SizedBox(height: 8),
              Text(strings.pickupAddress),
              const Text('12:00–00:00'),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () =>
                    _open(context, Uri(scheme: 'tel', path: _phone)),
                icon: const Icon(Icons.phone_outlined),
                label: const Text('+374 41 321 233'),
              ),
              TextButton.icon(
                onPressed: () => _open(context, Uri.https('kimono.am', '/')),
                icon: const Icon(Icons.language_outlined),
                label: const Text('kimono.am'),
              ),
              TextButton.icon(
                onPressed: () => _open(
                  context,
                  Uri.https('www.instagram.com', '/sushi.kimono_/'),
                ),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('@sushi.kimono_'),
              ),
              FilledButton.icon(
                onPressed: () => _open(context, _map),
                icon: const Icon(Icons.map_outlined),
                label: Text(strings.openMap),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // The operating system could not open a handler.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.actionUnavailable)),
    );
  }
}
