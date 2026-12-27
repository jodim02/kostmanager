import 'package:flutter/material.dart';
import 'services/admin_service.dart';
import 'admin_password_reset_page.dart';
import 'admin_mitra_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    required this.admin,
    required this.onLogout,
  });

  final Map<String, dynamic> admin;
  final Future<void> Function() onLogout;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  static const blue = Color(0xff2563eb);
  static const ink = Color(0xff1e293b);
  static const muted = Color(0xff64748b);
  static const green = Color(0xff059669);
  static const amber = Color(0xffb45309);
  static const red = Color(0xffdc2626);
  static const background = Color(0xfff4f7fc);
  static const line = Color(0xffe2e8f0);

  late Future<Map<String, dynamic>> _dashboard;
  final Set<int> _processing = {};
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _dashboard = AdminService.getDashboard();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final next = AdminService.getDashboard();
    setState(() => _dashboard = next);
    try {
      await next;
    } catch (_) {
      // FutureBuilder menampilkan pesan kesalahan dan tombol coba lagi.
    }
  }

  String _read(dynamic value, [String fallback = 'Belum diisi']) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _error(Object? error) {
    final text = error?.toString() ?? 'Terjadi kesalahan.';
    return text.replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  void _message(String text) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _confirmPartner(Map<String, dynamic> partner, String status) async {
    final id = int.tryParse(partner['id'].toString());
    if (id == null || id < 1) {
      _message('ID pendaftar tidak valid.');
      return;
    }
    if (_processing.contains(id) || _loggingOut) return;

    final approve = status == 'approved';
    final action = approve ? 'Setujui' : 'Tolak';
    final name = _read(partner['nama_kost']);

    setState(() => _processing.add(id));
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('$action pendaftaran?'),
          content: Text(
            approve
                ? 'Akun $name akan dapat digunakan untuk login sebagai pemilik kost.'
                : 'Akun $name tidak akan dapat digunakan untuk login. Data pendaftaran tetap tersimpan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: approve ? green : red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(action),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      await AdminService.konfirmasiMitra(id, status);
      if (!mounted) return;

      _message(
        approve
            ? 'Pendaftaran berhasil disetujui.'
            : 'Pendaftaran berhasil ditolak.',
      );
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      _message(_error(error));
      await _refresh();
    } finally {
      if (mounted) setState(() => _processing.remove(id));
    }
  }

  Future<void> _logout() async {
    if (_loggingOut || _processing.isNotEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari administrator?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loggingOut = true);
    try {
      await widget.onLogout();
    } catch (error) {
      _message(_error(error));
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  Widget _panel({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x081e293b),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }

  Widget _statCard(
    String title,
    dynamic count,
    IconData icon,
    Color color,
  ) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(icon, color),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: muted,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _read(count, '0'),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stats(Map<String, dynamic> stats) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = _statCard(
          'Total Mitra Kost',
          stats['total_mitra'],
          Icons.groups_outlined,
          blue,
        );
        final pending = _statCard(
          'Menunggu Konfirmasi',
          stats['total_pending'],
          Icons.pending_actions_outlined,
          amber,
        );
        if (constraints.maxWidth < 320) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              total,
              const SizedBox(height: 12),
              pending,
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: total),
              const SizedBox(width: 12),
              Expanded(child: pending),
            ],
          ),
        );
      },
    );
  }

  Widget _field(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 3),
          SelectableText(
            _read(value),
            style: const TextStyle(color: ink, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _partnerCard(Map<String, dynamic> partner) {
    final id = int.tryParse(partner['id'].toString());
    final processing = id != null && _processing.contains(id);
    final disabled = id == null || processing || _loggingOut;

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _iconBox(Icons.apartment_rounded, blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _read(partner['nama_lengkap']),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _read(partner['nama_kost']),
                      style: const TextStyle(color: muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xfffff3d6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Menunggu',
              style: TextStyle(
                color: amber,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _field('Alamat Kost', partner['alamat_kost']),
          _field('Username', partner['username']),
          _field('Email', partner['email']),
          _field('Tanggal Daftar', partner['created_at']),
          const SizedBox(height: 16),
          if (processing)
            const LinearProgressIndicator()
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: disabled
                        ? null
                        : () => _confirmPartner(partner, 'approved'),
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Setujui'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: disabled
                        ? null
                        : () => _confirmPartner(partner, 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: red,
                      side: const BorderSide(color: red),
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _partners(List<Map<String, dynamic>> partners) {
    if (partners.isEmpty) {
      return _panel(
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(Icons.task_alt_outlined, color: green, size: 38),
              SizedBox(height: 12),
              Text(
                'Tidak ada pendaftar yang menunggu konfirmasi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ],
          ),
        ),
      );
    }

    // Daftar satu kolom memastikan alamat panjang tetap terbaca.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final partner in partners)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _partnerCard(partner),
          ),
      ],
    );
  }

  Widget _content(Map<String, dynamic> data) {
    final rawStats = data['statistik'];
    final rawPartners = data['pendaftar'];

    if (rawStats is! Map || rawPartners is! List) {
      return _panel(
        child: Column(
          children: [
            const Text('Format data dashboard tidak sesuai.'),
            TextButton(onPressed: _refresh, child: const Text('Coba lagi')),
          ],
        ),
      );
    }

    final stats = Map<String, dynamic>.from(rawStats);
    final partners = rawPartners
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stats(stats),
        const SizedBox(height: 16),

        _panel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _iconBox(
              Icons.groups_outlined,
              blue,
            ),
            title: const Text(
              'Manajemen Mitra Kost',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            subtitle: const Text(
              'Daftar mitra, detail, dan status akun.',
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: blue,
            ),
            onTap: _loggingOut || _processing.isNotEmpty
                ? null
                : () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const AdminMitraPage(),
                      ),
                    );

                    if (mounted) await _refresh();
                  },
          ),
        ),
        const SizedBox(height: 16),
        _panel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _iconBox(Icons.lock_reset, blue),
            title: const Text('Permintaan Reset Kata Sandi',
              style: TextStyle(fontWeight: FontWeight.w700, color: ink)),
            subtitle: const Text('Verifikasi pemilik dan terbitkan kode reset sementara.'),
            trailing: const Icon(Icons.chevron_right, color: blue),
            onTap: _loggingOut || _processing.isNotEmpty ? null : () {
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const AdminPasswordResetPage(),
              ));
            },
          ),
        ),
        const SizedBox(height: 26),
        const Text(
          'Konfirmasi Pendaftar Mitra',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: ink,
          ),
        ),
        const SizedBox(height: 12),
        _partners(partners),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings_outlined, color: blue),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'KostManager Admin',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loggingOut ? null : _refresh,
            icon: const Icon(Icons.refresh, color: blue),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _loggingOut || _processing.isNotEmpty ? null : _logout,
            icon: const Icon(Icons.logout, color: red),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Dashboard Administrator',
                        style: TextStyle(
                          color: ink,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Selamat datang, ${_read(widget.admin['nama_lengkap'], 'Administrator')}.',
                        style: const TextStyle(color: muted),
                      ),
                      const SizedBox(height: 22),
                      FutureBuilder<Map<String, dynamic>>(
                        future: _dashboard,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState != ConnectionState.done) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(30),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          if (snapshot.hasError || !snapshot.hasData) {
                            return _panel(
                              child: Column(
                                children: [
                                  const Icon(Icons.error_outline, color: red),
                                  const SizedBox(height: 8),
                                  Text(
                                    snapshot.hasError
                                        ? _error(snapshot.error)
                                        : 'Data dashboard tidak tersedia.',
                                    textAlign: TextAlign.center,
                                  ),
                                  TextButton(
                                    onPressed: _refresh,
                                    child: const Text('Coba lagi'),
                                  ),
                                ],
                              ),
                            );
                          }
                          return _content(snapshot.data!);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
