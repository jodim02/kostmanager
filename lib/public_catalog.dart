import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/public_catalog_service.dart';

const _blue = Color(0xff2563eb);
const _ink = Color(0xff13213d);
const _muted = Color(0xff64748b);
const _line = Color(0xffdfe7f2);
const _green = Color(0xff047857);

String _text(Map<String, dynamic> room, String key,
    [String fallback = 'Belum diisi']) {
  final value = room[key]?.toString().trim() ?? '';
  return value.isEmpty ? fallback : value;
}

String _price(dynamic value) {
  final number = num.tryParse(value.toString()) ?? 0;
  final digits = number.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.',
  );
  return 'Rp $digits';
}

bool _available(Map<String, dynamic> room) => room['status'] == 'Kosong';

Widget _photo(Map<String, dynamic> room, double height) {
  final uri = Uri.tryParse(_text(room, 'foto_url', ''));
  final placeholder = Container(
    height: height,
    width: double.infinity,
    color: const Color(0xffe8eef8),
    child: const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bed_outlined, size: 46, color: _muted),
          SizedBox(height: 6),
          Text('Belum ada foto', style: TextStyle(color: _muted)),
        ],
      ),
    ),
  );
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return placeholder;
  }
  return Image.network(
    uri.toString(), height: height, width: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stack) => placeholder,
  );
}

Widget _status(Map<String, dynamic> room) {
  final available = _available(room);
  final color = available ? _green : _muted;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withAlpha(24),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(available ? 'Tersedia' : 'Terisi',
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

class PublicCatalog extends StatefulWidget {
  const PublicCatalog({super.key});

  @override
  State<PublicCatalog> createState() => _PublicCatalogState();
}

class _PublicCatalogState extends State<PublicCatalog> {
  late Future<List<Map<String, dynamic>>> _future;
  String _search = '';
  String _statusFilter = 'Kosong';
  int _maxPrice = 0;

  @override
  void initState() {
    super.initState();
    _future = PublicCatalogService.list();
  }

  void _refresh() {
    setState(() => _future = PublicCatalogService.list());
  }

  List<Map<String, dynamic>> _filter(List<Map<String, dynamic>> rooms) {
    final search = _search.trim().toLowerCase();
    return rooms.where((room) {
      final match = ['nama_kost', 'alamat_kost', 'nomor_kamar', 'tipe_kamar']
          .any((key) => _text(room, key, '').toLowerCase().contains(search));
      final harga = num.tryParse(room['harga_sewa'].toString()) ?? 0;
      return match &&
          (_statusFilter == 'Semua' || room['status'] == _statusFilter) &&
          (_maxPrice == 0 || harga <= _maxPrice);
    }).toList();
  }

  Widget _card(Map<String, dynamic> room) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _photo(room, 155),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _status(room),
                const SizedBox(height: 10),
                Text(_text(room, 'nama_kost'), maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
                const SizedBox(height: 4),
                Text('Kamar ${_text(room, 'nomor_kamar')} · ${_text(room, 'tipe_kamar')}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 17, color: _muted),
                  const SizedBox(width: 4),
                  Expanded(child: Text(_text(room, 'alamat_kost'),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted))),
                ]),
                const SizedBox(height: 12),
                Text('${_price(room['harga_sewa'])} / bulan',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _blue)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final id = int.tryParse(room['id'].toString());
                      if (id == null || id < 1) return;
                      await Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => PublicRoomDetailPage(roomId: id),
                      ));
                      if (mounted) _refresh();
                    },
                    child: const Text('Lihat Detail'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= 1080 ? 4 :
          constraints.maxWidth >= 760 ? 3 :
          constraints.maxWidth >= 500 ? 2 : 1;
      final cardWidth = (constraints.maxWidth - (columns - 1) * 16) / columns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(child: Text('Temukan Kamar Kost',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: _ink))),
            IconButton(onPressed: _refresh, tooltip: 'Muat ulang katalog',
                icon: const Icon(Icons.refresh, color: _blue)),
          ]),
          const Text('Cari kamar dari mitra KostManager yang sudah disetujui.',
              style: TextStyle(color: _muted)),
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) => setState(() => _search = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari nama kost, alamat, tipe, atau nomor kamar',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12, runSpacing: 10,
            children: [
              SizedBox(
                width: constraints.maxWidth < 220 ? constraints.maxWidth : 215,
                child: DropdownButtonFormField<String>(
                  initialValue: _statusFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Ketersediaan'),
                  items: const [
                    DropdownMenuItem(value: 'Kosong', child: Text('Tersedia')),
                    DropdownMenuItem(value: 'Semua', child: Text('Semua kamar')),
                    DropdownMenuItem(value: 'Terisi', child: Text('Terisi')),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v ?? 'Kosong'),
                ),
              ),
              SizedBox(
                width: constraints.maxWidth < 220 ? constraints.maxWidth : 215,
                child: DropdownButtonFormField<int>(
                  initialValue: _maxPrice,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Harga maksimal'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Semua harga')),
                    DropdownMenuItem(value: 500000, child: Text('Rp500.000')),
                    DropdownMenuItem(value: 1000000, child: Text('Rp1.000.000')),
                    DropdownMenuItem(value: 2000000, child: Text('Rp2.000.000')),
                  ],
                  onChanged: (v) => setState(() => _maxPrice = v ?? 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Katalog tidak dapat dimuat. Periksa koneksi server.'),
                  TextButton(onPressed: _refresh, child: const Text('Coba Lagi')),
                ]);
              }
              final rooms = _filter(snapshot.data ?? []);
              if (rooms.isEmpty) {
                return const Text('Tidak ada kamar yang sesuai dengan filter.');
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${rooms.length} kamar ditemukan',
                    style: const TextStyle(color: _muted)),
                const SizedBox(height: 12),
                Wrap(spacing: 16, runSpacing: 16, children: [
                  for (final room in rooms)
                    SizedBox(width: cardWidth, child: _card(room)),
                ]),
              ]);
            },
          ),
        ],
      );
    });
  }
}

class PublicRoomDetailPage extends StatefulWidget {
  const PublicRoomDetailPage({super.key, required this.roomId});
  final int roomId;

  @override
  State<PublicRoomDetailPage> createState() => _PublicRoomDetailPageState();
}

class _PublicRoomDetailPageState extends State<PublicRoomDetailPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = PublicCatalogService.detail(widget.roomId);
  }

  void _refresh() {
    setState(() => _future = PublicCatalogService.detail(widget.roomId));
  }

  Future<void> _contact(Map<String, dynamic> room) async {
    final phone = _text(room, 'kontak_kost', '').replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[1-9][0-9]{7,14}$').hasMatch(phone)) return;
    final message = 'Halo, saya tertarik dengan kamar ${_text(room, 'nomor_kamar')} '
        'di ${_text(room, 'nama_kost')}. Apakah kamar masih tersedia?';
    try {
      final ok = await launchUrl(
        Uri.https('wa.me', '/$phone', {'text': message}),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('WhatsApp tidak dapat dibuka.');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
        );
      }
    }
  }

  Widget _detail(String title, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (icon != null) ...[Icon(icon, size: 18, color: _blue), const SizedBox(width: 6)],
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
        ]),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: _muted, height: 1.5)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fc),
      appBar: AppBar(title: const Text('Detail Kamar Kost'),
          actions: [IconButton(onPressed: _refresh, tooltip: 'Muat ulang', icon: const Icon(Icons.refresh))]),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Detail kamar tidak dapat dimuat.'),
              TextButton(onPressed: _refresh, child: const Text('Coba Lagi')),
            ]));
          }
          final room = snapshot.data!;
          final phone = _text(room, 'kontak_kost', '');
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Card(
                margin: EdgeInsets.zero, elevation: 0, color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: _line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _photo(room, 260),
                  Padding(padding: const EdgeInsets.all(22),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _status(room),
                      const SizedBox(height: 12),
                      Text(_text(room, 'nama_kost'), style: const TextStyle(fontSize: 28,
                          fontWeight: FontWeight.w800, color: _ink)),
                      Text('${_price(room['harga_sewa'])} / bulan',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _blue)),
                      const SizedBox(height: 20),
                      _detail('Alamat', _text(room, 'alamat_kost'), icon: Icons.location_on_outlined),
                      _detail('Nomor kamar', _text(room, 'nomor_kamar'), icon: Icons.meeting_room_outlined),
                      _detail('Tipe kamar', _text(room, 'tipe_kamar'), icon: Icons.bed_outlined),
                      _detail('Fasilitas', _text(room, 'fasilitas', 'Belum diinformasikan')),
                      _detail('Deskripsi', _text(room, 'deskripsi', 'Belum diinformasikan')),
                      const SizedBox(height: 8),
                      if (phone.isNotEmpty)
                        SizedBox(width: double.infinity, child: FilledButton.icon(
                          onPressed: _available(room) ? () => _contact(room) : null,
                          icon: const Icon(Icons.chat_outlined),
                          label: Text(_available(room) ? 'Hubungi Pemilik via WhatsApp' : 'Kamar sedang terisi'),
                        ))
                      else const Text('Kontak publik belum ditambahkan oleh pemilik kost.',
                          style: TextStyle(color: _muted)),
                    ]),
                  ),
                ]),
              ),
            )),
          );
        },
      ),
    );
  }
}
