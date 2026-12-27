import 'package:flutter/material.dart';

const labels = {
  'identity': 'Username atau Email',
  'password': 'Kata Sandi',
  'nama_lengkap': 'Nama Lengkap',
  'nama_kost': 'Nama Kost',
  'alamat_kost': 'Alamat Kost',
  'kontak_kost': 'WhatsApp Kost (publik, opsional)',
  'foto_url': 'URL Foto HTTPS (opsional)',
  'fasilitas': 'Fasilitas Kamar (opsional)',
  'deskripsi': 'Deskripsi Kamar (opsional)',
  'username': 'Username',
  'email': 'Email',
  'nomor_kamar': 'Nomor Kamar',
  'tipe_kamar': 'Tipe Kamar',
  'harga_sewa': 'Harga Sewa per Bulan (Rp)',
  'status': 'Status',
  'kamar_id': 'Pilih Kamar Kosong',
  'nama_penyewa': 'Nama Penyewa',
  'no_hp': 'Nomor WhatsApp',
  'tanggal_masuk': 'Tanggal Masuk',
  'tanggal_jatuh_tempo': 'Tanggal Jatuh Tempo (1–31)',
  'jumlah': 'Jumlah Pembayaran (Rp)',
  'metode_bayar': 'Metode Pembayaran',
  'tanggal_bayar': 'Tanggal Bayar',
  'sandi_lama': 'Kata Sandi Lama',
  'sandi_baru': 'Kata Sandi Baru',
  'konfirmasi_sandi': 'Konfirmasi Kata Sandi',
};
String iso(DateTime d) => d.toIso8601String().substring(0, 10);

class EntryForm extends StatefulWidget {
  const EntryForm({
    super.key,
    required this.fields,
    required this.submit,
    required this.save,
    this.initial = const {},
    this.choices = const {},
  });
  final List<String> fields;
  final String submit;
  final Map<String, dynamic> initial;
  final Map<String, Map<String, String>> choices;
  final Future<void> Function(Map<String, dynamic>) save;
  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final key = GlobalKey<FormState>();
  final controllers = <String, TextEditingController>{};
  final visible = <String>{};
  bool sending = false;
  String error = '';
  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      final options = widget.choices[f];
      controllers[f] = TextEditingController(
        text:
            (widget.initial[f] ??
                    (options != null && options.isNotEmpty
                        ? options.keys.first
                        : ''))
                .toString(),
      );
    }
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> send() async {
    if (sending || !key.currentState!.validate()) return;
    setState(() {
      sending = true;
      error = '';
    });
    try {
      await widget.save({
        for (final f in widget.fields) f: controllers[f]!.text,
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Widget field(String f) {
    final c = controllers[f]!;
    final options = widget.choices[f];
    final secret = f == 'password' || f.contains('sandi');
    final date = ['tanggal_masuk', 'tanggal_bayar'].contains(f);
    final address = ['alamat_kost', 'fasilitas', 'deskripsi'].contains(f);
    final optional = ['kontak_kost', 'foto_url', 'fasilitas', 'deskripsi'].contains(f);
    final numeric = ['harga_sewa', 'jumlah', 'tanggal_jatuh_tempo'].contains(f);
    final decoration = InputDecoration(
      labelText: labels[f],
      suffixIcon: secret
          ? IconButton(
              icon: Icon(
                visible.contains(f) ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => setState(() {
                if (!visible.remove(f)) visible.add(f);
              }),
            )
          : date
          ? const Icon(Icons.calendar_today_outlined)
          : null,
    );
    if (options != null)
      return DropdownButtonFormField<String>(
        initialValue: options.containsKey(c.text) ? c.text : null,
        isExpanded: true,
        decoration: decoration,
        items: options.entries
            .map(
              (e) => DropdownMenuItem(
                value: e.key,
                child: Text(e.value, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (v) => c.text = v ?? '',
        validator: (v) => v == null ? 'Pilih salah satu' : null,
      );
    return TextFormField(
      controller: c,
      decoration: decoration,
      minLines: address ? 2 : 1,
      maxLines: address ? 3 : 1,
      maxLength: f == 'deskripsi' ? 2000 :
          f == 'foto_url' ? 1000 :
          f == 'kontak_kost' ? 25 :
          address ? 500 : null,
      obscureText: secret && !visible.contains(f),
      readOnly: date,
      keyboardType: address
          ? TextInputType.multiline
          : numeric
          ? TextInputType.number
          : f == 'email'
          ? TextInputType.emailAddress
          : (f == 'no_hp' || f == 'kontak_kost')
          ? TextInputType.phone
          : TextInputType.text,
      onTap: date
          ? () async {
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(c.text) ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2200),
              );
              if (d != null && mounted) c.text = iso(d);
            }
          : null,
      validator: (v) {
        if (optional && (v == null || v.trim().isEmpty)) return null;
        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
        if (f == 'foto_url') {
          final uri = Uri.tryParse(v.trim());
          if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
            return 'Gunakan URL foto HTTPS yang valid';
          }
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: key,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in widget.fields)
          Padding(padding: const EdgeInsets.only(bottom: 14), child: field(f)),
        if (error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(error, style: const TextStyle(color: Colors.red)),
          ),
        FilledButton(
          onPressed: sending ? null : send,
          child: Text(sending ? 'Memproses…' : widget.submit),
        ),
      ],
    ),
  );
}
