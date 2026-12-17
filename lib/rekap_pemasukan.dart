import 'package:flutter/material.dart';

import 'database.dart';
import 'services/api_database.dart';

class RekapPemasukan extends StatefulWidget {
  const RekapPemasukan({
    super.key,
    required this.storage,
    required this.bulanAwal,
  });

  final KostApiDatabase storage;

  // Periode yang sedang dibuka di halaman Keuangan, misalnya 2026-07.
  final String bulanAwal;

  @override
  State<RekapPemasukan> createState() => _RekapPemasukanState();
}

class _RekapPemasukanState extends State<RekapPemasukan> {
  static const biru = Color(0xff2563eb);
  static const hijau = Color(0xff059669);

  static const namaBulan = [
    'Januari', 'Februari', 'Maret', 'April',
    'Mei', 'Juni', 'Juli', 'Agustus',
    'September', 'Oktober', 'November', 'Desember',
  ];

  late DateTime dari;
  late DateTime sampai;

  bool memuat = false;
  bool sudahTampil = false;
  String pesan = '';
  num total = 0;

  // Kunci berupa tahun-bulan, misalnya 2026-07.
  Map<String, RowData> hasil = {};

  @override
  void initState() {
    super.initState();
    dari = DateTime.parse('${widget.bulanAwal}-01');
    sampai = dari;
  }

  String kodeBulan(DateTime tanggal) {
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '${tanggal.year}-$bulan';
  }

  String labelBulan(DateTime tanggal) {
    return '${namaBulan[tanggal.month - 1]} ${tanggal.year}';
  }

  String rupiah(num nilai) {
    final angka = nilai.round().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}.',
    );
    return 'Rp $angka';
  }

  // Membuat satu baris untuk setiap bulan, termasuk bulan dengan Rp 0.
  Iterable<DateTime> get daftarBulan sync* {
    var bulan = dari;

    while (!bulan.isAfter(sampai)) {
      yield bulan;
      bulan = DateTime(bulan.year, bulan.month + 1);
    }
  }

  Future<DateTime?> pilihBulan(DateTime pilihanSekarang) {
    var tahun = pilihanSekarang.year;

    return showDialog<DateTime>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, ubah) => AlertDialog(
          title: Row(
            children: [
              IconButton(
                tooltip: 'Tahun sebelumnya',
                onPressed: () => ubah(() => tahun--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text('$tahun', textAlign: TextAlign.center),
              ),
              IconButton(
                tooltip: 'Tahun berikutnya',
                onPressed: () => ubah(() => tahun++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          content: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < namaBulan.length; i++)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: biru,
                        backgroundColor:
                            tahun == pilihanSekarang.year &&
                                    i + 1 == pilihanSekarang.month
                                ? const Color(0xffeff6ff)
                                : null,
                      ),
                      onPressed: () => Navigator.pop(
                        dialog,
                        DateTime(tahun, i + 1),
                      ),
                      child: Text(namaBulan[i]),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> ubahBulan({required bool bulanMulai}) async {
    final pilihan = await pilihBulan(bulanMulai ? dari : sampai);
    if (pilihan == null || !mounted) return;

    setState(() {
      if (bulanMulai) {
        dari = pilihan;

        // Jika awal dimajukan melewati akhir, mulai dari periode satu bulan.
        if (sampai.isBefore(dari)) sampai = dari;
      } else {
        sampai = pilihan;
      }

      sudahTampil = false;
      pesan = sampai.isBefore(dari)
          ? 'Sampai Bulan harus sama atau setelah Dari Bulan.'
          : '';
    });
  }

  Future<void> tampilkanRekap() async {
    if (memuat || sampai.isBefore(dari)) return;

    setState(() {
      memuat = true;
      pesan = '';
      sudahTampil = false;
    });

    try {
      final data = await widget.storage.call('rekap_pemasukan', {
        'dari': kodeBulan(dari),
        'sampai': kodeBulan(sampai),
      });

      final baris = List<RowData>.from(data['rekap']);
      final jumlah = baris.fold<num>(
        0,
        (nilai, item) => nilai + (item['pemasukan'] as num),
      );

      if (!mounted) return;
      setState(() {
        hasil = {for (final item in baris) item['bulan'] as String: item};
        total = jumlah;
        sudahTampil = true;
      });
    } catch (e) {
      if (mounted) setState(() => pesan = e.toString());
    } finally {
      if (mounted) setState(() => memuat = false);
    }
  }

  Widget kolomBulan(String judul, DateTime tanggal, bool bulanMulai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          judul,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        OutlinedButton(
          onPressed: memuat ? null : () => ubahBulan(bulanMulai: bulanMulai),
          style: OutlinedButton.styleFrom(
            foregroundColor: biru,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            side: const BorderSide(color: Color(0xffdbeafe)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(labelBulan(tanggal), textAlign: TextAlign.center),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text(
        'Rekap Pemasukan',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Periode berdasarkan tanggal pembayaran.',
                style: TextStyle(fontSize: 12, color: Color(0xff64748b)),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: kolomBulan('Dari Bulan', dari, true)),
                  const SizedBox(width: 10),
                  Expanded(child: kolomBulan('Sampai Bulan', sampai, false)),
                ],
              ),
              if (pesan.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  pesan,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: memuat || sampai.isBefore(dari)
                    ? null
                    : tampilkanRekap,
                icon: const Icon(Icons.summarize_outlined, size: 17),
                label: Text(memuat ? 'Memuat...' : 'Tampilkan Rekap'),
              ),
              if (sudahTampil) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xffecfdf5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pemasukan',
                        style: TextStyle(fontSize: 12, color: hijau),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rupiah(total),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: hijau,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final bulan in daftarBulan)
                  _barisBulan(bulan),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }

  Widget _barisBulan(DateTime bulan) {
    final item = hasil[kodeBulan(bulan)];
    final transaksi = item?['jumlah_transaksi'] ?? 0;
    final pemasukan = (item?['pemasukan'] as num?) ?? 0;

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        labelBulan(bulan),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text('$transaksi transaksi'),
      trailing: Text(
        rupiah(pemasukan),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}