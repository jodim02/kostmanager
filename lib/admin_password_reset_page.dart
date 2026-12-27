import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/password_reset_service.dart';

class AdminPasswordResetPage extends StatefulWidget {
  const AdminPasswordResetPage({super.key});

  @override
  State<AdminPasswordResetPage> createState() => _AdminPasswordResetPageState();
}

class _AdminPasswordResetPageState extends State<AdminPasswordResetPage> {
  static const blue = Color(0xff2563eb);
  late Future<List<Map<String, dynamic>>> requests;
  bool processing = false;

  @override
  void initState() {
    super.initState();
    requests = PasswordResetService.adminList();
  }

  void refresh() {
    if (mounted) setState(() => requests = PasswordResetService.adminList());
  }

  String readValue(dynamic value) {
    final s = value?.toString().trim() ?? '';
    return s.isEmpty ? 'Belum diisi' : s;
  }

  Future<void> decide(Map<String, dynamic> request, bool approve) async {
    if (processing) return;
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(approve ? 'Verifikasi identitas pemilik' : 'Batalkan permintaan reset?'),
        content: Text(approve
          ? 'Pastikan pemohon benar-benar pemilik akun ${readValue(request['username'])}. Verifikasi langsung atau melalui kontak tepercaya yang sudah diketahui sebelumnya. Jangan menyetujui hanya karena nama, email, alamat, atau nomor kost cocok. Setelah diterbitkan, sampaikan kode secara pribadi kepada pemilik yang sudah diverifikasi.'
          : 'Kode yang telah diterbitkan (jika ada) tidak dapat digunakan lagi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Kembali')),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(approve ? 'Identitas Terverifikasi' : 'Batalkan'),
          ),
        ],
      ),
    );
    if (answer != true || !mounted || processing) return;
    setState(() => processing = true);
    try {
      final result = await PasswordResetService.decide(request, approve: approve);
      if (!mounted) return;
      if (approve) {
        final code = result['code'];
        if (code is! String || code.isEmpty) throw Exception('Kode tidak tersedia. Batalkan kode dan ajukan ulang.');
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialog) => AlertDialog(
            title: const Text('Kode Reset Sementara'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Berlaku 15 menit, hanya sekali pakai. Kode tidak ditampilkan kembali. Berikan secara pribadi kepada pemilik yang telah diverifikasi.'),
                const SizedBox(height: 16),
                SelectableText(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (dialog.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode disalin. Hapus dari clipboard setelah digunakan.')));
                  }
                },
                child: const Text('Salin Kode'),
              ),
              FilledButton(onPressed: () => Navigator.pop(dialog), child: const Text('Tutup')),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permintaan reset dibatalkan.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''))));
      }
    } finally {
      if (mounted) {
        setState(() => processing = false);
        refresh();
      }
    }
  }

  Widget requestCard(Map<String, dynamic> item) {
    final issued = item['status'] == 'issued';
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const Icon(Icons.account_circle_outlined, color: blue, size: 32),
              const SizedBox(width: 10),
              Expanded(child: Text(readValue(item['nama_lengkap']), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17))),
            ]),
            const SizedBox(height: 8),
            Text('Kost: ${readValue(item['nama_kost'])}'),
            Text('Username: ${readValue(item['username'])}'),
            Text('Email terdaftar: ${readValue(item['email'])}'),
            Text('Alamat: ${readValue(item['alamat_kost'])}'),
            Text('Diajukan: ${readValue(item['requested_at'])}'),
            const SizedBox(height: 12),
            Text(issued ? 'Kode telah diterbitkan • berlaku hingga ${readValue(item['expires_at'])}' : 'Menunggu verifikasi identitas',
              style: TextStyle(color: issued ? const Color(0xff047857) : const Color(0xffb45309), fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 8, children: [
              if (!issued) FilledButton(
                onPressed: processing ? null : () => decide(item, true),
                child: const Text('Verifikasi & Buat Kode'),
              ),
              OutlinedButton(
                onPressed: processing ? null : () => decide(item, false),
                child: Text(issued ? 'Cabut Kode' : 'Tolak'),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !processing,
    child: Scaffold(
      backgroundColor: const Color(0xfff4f7fc),
      appBar: AppBar(
        title: const Text('Permintaan Reset Sandi'),
        backgroundColor: Colors.white,
        actions: [IconButton(
          onPressed: processing ? null : refresh,
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh, color: blue),
        )],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: requests,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(snapshot.error.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''), textAlign: TextAlign.center),
                  TextButton(onPressed: refresh, child: const Text('Coba lagi')),
                ]),
              ));
            }
            final items = snapshot.data ?? [];
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('${items.where((x) => x['status'] == 'pending').length} menunggu verifikasi',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text('Verifikasi identitas terlebih dahulu. Jangan memberikan kode kepada pihak yang tidak berhak.'),
                      const SizedBox(height: 14),
                      if (items.isEmpty) const Card(child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Tidak ada permintaan aktif.'),
                      )),
                      for (final item in items) requestCard(item),
                      if (processing) const LinearProgressIndicator(),
                    ],
                  ),
                )),
              ],
            );
          },
        ),
      ),
    ),
  );
}
