import 'package:flutter/material.dart';
import 'services/admin_mitra_service.dart';

const _blue = Color(0xff2563eb);
const _ink = Color(0xff1e293b);
const _muted = Color(0xff64748b);
const _bg = Color(0xfff4f7fc);

String _read(dynamic value, [String fallback = 'Belum diisi']) {
  final s = value?.toString().trim() ?? '';
  return s.isEmpty ? fallback : s;
}

String _error(Object? e) => (e?.toString() ?? 'Terjadi kesalahan.')
    .replaceFirst(RegExp(r'^Exception:\s*'), '');

String _statusLabel(String value) {
  switch (value) {
    case 'approved':
      return 'Aktif';
    case 'suspended':
      return 'Nonaktif';
    case 'pending':
      return 'Menunggu';
    case 'rejected':
      return 'Ditolak';
    default:
      return 'Tidak diketahui';
  }
}

Color _statusColor(String value) {
  switch (value) {
    case 'approved':
      return const Color(0xff047857);
    case 'suspended':
    case 'rejected':
      return const Color(0xffb91c1c);
    case 'pending':
      return const Color(0xffb45309);
    default:
      return _muted;
  }
}

Widget _badge(String status) {
  final color = _statusColor(status);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(_statusLabel(status),
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
  );
}

Widget _panel({required Widget child}) => Card(
  elevation: 0,
  color: Colors.white,
  margin: const EdgeInsets.only(bottom: 12),
  shape: RoundedRectangleBorder(
    side: const BorderSide(color: Color(0xffe2e8f0)),
    borderRadius: BorderRadius.circular(16),
  ),
  child: Padding(padding: const EdgeInsets.all(18), child: child),
);

class AdminMitraPage extends StatefulWidget {
  const AdminMitraPage({super.key});

  @override
  State<AdminMitraPage> createState() => _AdminMitraPageState();
}

class _AdminMitraPageState extends State<AdminMitraPage> {
  late Future<List<Map<String, dynamic>>> _items;
  String _query = '';
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _items = AdminMitraService.list();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final result = AdminMitraService.list();
    setState(() => _items = result);
    try {
      await result;
    } catch (_) {
      // FutureBuilder menampilkan kesalahan.
    }
  }

  Future<void> _openDetail(Map<String, dynamic> item) async {
    final id = int.tryParse(item['id'].toString());
    if (id == null || id < 1) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => AdminMitraDetailPage(userId: id)),
    );
    if (mounted) await _refresh();
  }

  Widget _partner(Map<String, dynamic> item) => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xffeff6ff),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.apartment_rounded, color: _blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_read(item['nama_kost']),
                    style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(_read(item['nama_lengkap']), style: const TextStyle(color: _muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _badge(_read(item['status_akun'], '')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Username: ${_read(item['username'])}'),
        const SizedBox(height: 4),
        Text('Alamat: ${_read(item['alamat_kost'])}',
          style: const TextStyle(color: _muted)),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => _openDetail(item),
          icon: const Icon(Icons.info_outline),
          label: const Text('Lihat Detail'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      title: const Text('Manajemen Mitra'),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      actions: [
        IconButton(
          onPressed: _refresh,
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh, color: _blue),
        ),
      ],
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                            decoration: const InputDecoration(
                              labelText: 'Cari mitra',
                              hintText: 'Nama kost, pemilik, username, atau alamat',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _filter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Status akun',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('Semua status')),
                              DropdownMenuItem(value: 'approved', child: Text('Aktif')),
                              DropdownMenuItem(value: 'suspended', child: Text('Nonaktif')),
                              DropdownMenuItem(value: 'pending', child: Text('Menunggu konfirmasi')),
                              DropdownMenuItem(value: 'rejected', child: Text('Ditolak')),
                            ],
                            onChanged: (value) => setState(() => _filter = value ?? 'all'),
                          ),
                        ],
                      ),
                    ),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _items,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(child: Padding(
                            padding: EdgeInsets.all(28),
                            child: CircularProgressIndicator(),
                          ));
                        }
                        if (snapshot.hasError) {
                          return _panel(child: Column(children: [
                            Text(_error(snapshot.error), textAlign: TextAlign.center),
                            TextButton(onPressed: _refresh, child: const Text('Coba lagi')),
                          ]));
                        }
                        final all = snapshot.data ?? [];
                        final filtered = all.where((item) {
                          if (_filter != 'all' && item['status_akun'] != _filter) return false;
                          return ['nama_lengkap', 'nama_kost', 'username', 'alamat_kost']
                            .any((key) => _read(item[key], '').toLowerCase().contains(_query));
                        }).toList();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text('${filtered.length} dari ${all.length} akun',
                                style: const TextStyle(color: _muted, fontWeight: FontWeight.w600)),
                            ),
                            if (filtered.isEmpty)
                              _panel(child: const Text('Tidak ada mitra yang sesuai.', textAlign: TextAlign.center)),
                            for (final item in filtered) _partner(item),
                          ],
                        );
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

class AdminMitraDetailPage extends StatefulWidget {
  const AdminMitraDetailPage({super.key, required this.userId});
  final int userId;

  @override
  State<AdminMitraDetailPage> createState() => _AdminMitraDetailPageState();
}

class _AdminMitraDetailPageState extends State<AdminMitraDetailPage> {
  late Future<Map<String, dynamic>> _detail;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _detail = AdminMitraService.detail(widget.userId);
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final result = AdminMitraService.detail(widget.userId);
    setState(() => _detail = result);
    try {
      await result;
    } catch (_) {}
  }

  Future<void> _change(Map<String, dynamic> data, bool activate) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(activate ? 'Aktifkan kembali akun?' : 'Nonaktifkan akun?'),
        content: Text(activate
          ? '${_read(data['nama_kost'])} akan dapat login kembali dan kamar akan muncul kembali di katalog sesuai data yang ada.'
          : '${_read(data['nama_kost'])} tidak akan dapat login, sesi dan kode reset lama dicabut, dan kamar disembunyikan dari katalog publik. Data kamar, penyewa dan pembayaran tidak dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Kembali')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: activate ? const Color(0xff047857) : const Color(0xffb91c1c),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(activate ? 'Aktifkan' : 'Nonaktifkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      final message = await AdminMitraService.setActive(widget.userId, activate);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_error(e))));
      }
    } finally {
      if (mounted) {
        await _refresh();
        if (mounted) setState(() => _busy = false);
      }
    }
  }

  Widget _field(String label, dynamic value) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 4),
        SelectableText(_read(value), style: const TextStyle(color: _ink, fontSize: 15)),
      ],
    ),
  );

  Widget _content(Map<String, dynamic> item) {
    final status = _read(item['status_akun'], '');
    final canChange = status == 'approved' || status == 'suspended';
    final activate = status == 'suspended';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.apartment_rounded, size: 42, color: _blue),
            const SizedBox(height: 12),
            Text(_read(item['nama_kost']),
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 8),
            _badge(status),
            _field('Nama pemilik', item['nama_lengkap']),
            _field('Username', item['username']),
            _field('Email', item['email']),
            _field('Alamat kost', item['alamat_kost']),
            _field('Kontak kost', item['kontak_kost']),
            _field('Tanggal daftar', item['created_at']),
          ],
        )),
        _panel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Status Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
            const SizedBox(height: 8),
            Text(
              canChange
                ? activate
                  ? 'Akun nonaktif. Aktifkan kembali untuk mengizinkan pemilik login.'
                  : 'Akun aktif. Nonaktifkan hanya jika diperlukan. Data mitra tetap tersimpan.'
                : status == 'pending'
                    ? 'Gunakan menu Konfirmasi Pendaftar Mitra untuk menyetujui atau menolak pendaftaran.'
                    : 'Akun ini tidak dapat diaktifkan dari menu manajemen mitra.',
              style: const TextStyle(color: _muted, height: 1.5),
            ),
            if (canChange) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : () => _change(item, activate),
                style: FilledButton.styleFrom(
                  backgroundColor: activate ? const Color(0xff047857) : const Color(0xffb91c1c),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: Icon(activate ? Icons.check_circle_outline : Icons.block),
                label: Text(_busy ? 'Memproses…' : activate ? 'Aktifkan Kembali Akun' : 'Nonaktifkan Akun'),
              ),
            ],
          ],
        )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Detail Mitra'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: _busy ? null : _refresh,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh, color: _blue),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _detail,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: Padding(
                        padding: EdgeInsets.all(28),
                        child: CircularProgressIndicator(),
                      ));
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return _panel(child: Column(children: [
                        Text(_error(snapshot.error)),
                        TextButton(onPressed: _busy ? null : _refresh, child: const Text('Coba lagi')),
                      ]));
                    }
                    return _content(snapshot.data!);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
