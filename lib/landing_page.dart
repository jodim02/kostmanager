import 'package:flutter/material.dart';
import 'public_catalog.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.onOwnerLogin,
    required this.onRegister,
    required this.onAdminLogin,
    this.illustrationAsset,
  });

  final VoidCallback onOwnerLogin;
  final VoidCallback onRegister;
  final VoidCallback onAdminLogin;
  final String? illustrationAsset;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _catalogKey = GlobalKey();
  VoidCallback get onOwnerLogin => widget.onOwnerLogin;
  VoidCallback get onRegister => widget.onRegister;
  VoidCallback get onAdminLogin => widget.onAdminLogin;
  String? get illustrationAsset => widget.illustrationAsset;

  void _openCatalog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _catalogKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350));
      }
    });
  }

  static const _blue = Color(0xff2563eb);
  static const _ink = Color(0xff13213d);
  static const _muted = Color(0xff64748b);
  static const _teal = Color(0xff008e83);
  static const _background = Color(0xfff4f7fc);
  static const _line = Color(0xffdfe7f2);

  static const _features = <(IconData, String, String, Color)>[
    (Icons.meeting_room_outlined, 'Manajemen Kamar',
      'Pantau ketersediaan kamar.', _blue),
    (Icons.groups_outlined, 'Data Penyewa',
      'Kelola informasi penghuni.', _teal),
    (Icons.credit_card_outlined, 'Tagihan & Pembayaran',
      'Catat pembayaran bulanan.', _blue),
    (Icons.bar_chart_rounded, 'Rekap Pemasukan',
      'Lihat ringkasan keuangan.', _teal),
  ];

  void _showInfo(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showFeatures(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Fitur Utama'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final feature in _features) _featureTile(feature),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _brand() {
    return const Row(
      children: [
        Icon(Icons.home_work_outlined, color: _blue, size: 38),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'KostManager',
                style: TextStyle(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text('Manajemen Kost', style: TextStyle(color: _muted)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menu(IconData icon, String title, VoidCallback onTap,
      {bool selected = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(icon, color: selected ? _blue : _ink),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? _blue : _ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        selected: selected,
        selectedTileColor: const Color(0xffe5eeff),
        onTap: onTap,
      ),
    );
  }

  Widget _sidebar(BuildContext context, {BuildContext? drawerContext}) {
    void action(VoidCallback callback) {
      if (drawerContext != null) Navigator.pop(drawerContext);
      callback();
    }

    return Container(
      color: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          children: [
            Padding(padding: const EdgeInsets.all(8), child: _brand()),
            const SizedBox(height: 26),
            _menu(Icons.home_outlined, 'Beranda', () {
              if (drawerContext != null) Navigator.pop(drawerContext);
            }, selected: true),
            _menu(Icons.search, 'Daftar Kost', () => action(_openCatalog)),
            _menu(Icons.grid_view_outlined, 'Fitur',
              () => action(() => _showFeatures(
                context,
              ))),
            _menu(Icons.info_outline, 'Tentang Aplikasi', () {
              action(() => _showInfo(
                context,
                'Tentang KostManager',
                'KostManager membantu pemilik kost mengelola kamar, '
                'penyewa, tagihan, pembayaran dan rekap pemasukan.',
              ));
            }),
            _menu(Icons.help_outline, 'Bantuan', () {
              action(() => _showInfo(
                context,
                'Bantuan',
                'Pemilik kost dapat masuk atau membuat akun baru. '
                'Jika mengalami masalah akses, hubungi pengelola sistem.',
              ));
            }),
            const Divider(height: 32, color: _line),
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text('PEMILIK KOST',
                style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
            ),
            _menu(Icons.login, 'Login Pemilik Kost',
              () => action(onOwnerLogin)),
            _menu(Icons.person_add_alt_1_outlined, 'Daftar Akun',
              () => action(onRegister)),
            const Divider(height: 32, color: _line),
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text('ADMINISTRATOR',
                style: TextStyle(color: _muted, fontWeight: FontWeight.w700)),
            ),
            _menu(Icons.admin_panel_settings_outlined, 'Login Admin',
              () => action(onAdminLogin)),
          ],
        ),
      ),
    );
  }

  Widget _accessCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    required List<Widget> buttons,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: accent.withAlpha(110)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _iconBox(icon, accent, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      )),
                    const SizedBox(height: 4),
                    Text(subtitle,
                      style: const TextStyle(color: _muted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...buttons,
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color, {double size = 48}) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, size: size * .52, color: color),
    );
  }

  Widget _ownerCard() => _accessCard(
    icon: Icons.home_work_outlined,
    title: 'Pemilik Kost',
    subtitle: 'Kelola data kost Anda',
    accent: _blue,
    buttons: [
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
        ),
        onPressed: onOwnerLogin,
        child: const Text('Login Pemilik Kost'),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: _blue,
          side: const BorderSide(color: _blue),
          minimumSize: const Size(0, 44),
        ),
        onPressed: onRegister,
        child: const Text('Daftar Akun'),
      ),
    ],
  );

  Widget _adminCard() => _accessCard(
    icon: Icons.admin_panel_settings_outlined,
    title: 'Administrator',
    subtitle: 'Akses khusus admin',
    accent: _teal,
    buttons: [
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          side: const BorderSide(color: _ink),
          minimumSize: const Size(0, 44),
        ),
        onPressed: onAdminLogin,
        child: const Text('Login Admin'),
      ),
    ],
  );

  Widget _hero() {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 560;
      final titleSize = wide ? 56.0 : 38.0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffd5f2ee),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text('Kelola kost dalam satu aplikasi',
              style: TextStyle(color: _teal, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 20),
          Text('Kelola Kost',
            style: TextStyle(color: _ink, fontSize: titleSize,
              fontWeight: FontWeight.w900, height: 1.1)),
          Text('Lebih Mudah.',
            style: TextStyle(color: _blue, fontSize: titleSize,
              fontWeight: FontWeight.w900, height: 1.1)),
          const SizedBox(height: 18),
          const Text(
            'Atur kamar, penyewa, tagihan, dan pembayaran kost Anda '
            'dalam satu aplikasi.',
            style: TextStyle(color: _muted, fontSize: 17, height: 1.5),
          ),
          const SizedBox(height: 26),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _ownerCard()),
                const SizedBox(width: 14),
                Expanded(flex: 5, child: _adminCard()),
              ],
            )
          else ...[
            _ownerCard(),
            const SizedBox(height: 12),
            _adminCard(),
          ],
          if (illustrationAsset != null) ...[
            const SizedBox(height: 24),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Image.asset(
                  illustrationAsset!,
                  fit: BoxFit.contain,
                  semanticLabel: 'Ilustrasi bangunan kost',
                  errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _featureTile((IconData, String, String, Color) feature) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _iconBox(feature.$1, feature.$4),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feature.$2,
                  style: const TextStyle(color: _ink, fontSize: 16,
                    fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(feature.$3,
                  style: const TextStyle(color: _muted, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureCard() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(color: Color(0x0c13213d), blurRadius: 24,
          offset: Offset(0, 8)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Fitur Utama',
          style: TextStyle(color: _ink, fontSize: 23,
            fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        for (final feature in _features) _featureTile(feature),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 1000;
      final columns = constraints.maxWidth >= 1240;
      return Scaffold(
        backgroundColor: _background,
        appBar: desktop ? null : AppBar(
          automaticallyImplyLeading: true,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('KostManager',
            style: TextStyle(color: _ink, fontWeight: FontWeight.w800)),
        ),
        drawer: desktop ? null : Drawer(
          child: Builder(
            builder: (drawerContext) => _sidebar(
              context, drawerContext: drawerContext,
            ),
          ),
        ),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (desktop) ...[
                SizedBox(width: 250, child: _sidebar(context)),
                const VerticalDivider(width: 1, thickness: 1, color: _line),
              ],
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(desktop ? 30 : 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (columns) Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 7, child: _hero()),
                              const SizedBox(width: 22),
                              Expanded(flex: 4, child: _featureCard()),
                            ],
                          )
                          else Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _hero(),
                              const SizedBox(height: 24),
                              _featureCard(),
                            ],
                          ),
                          const SizedBox(height: 34),
                          PublicCatalog(key: _catalogKey),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
