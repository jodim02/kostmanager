import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'database.dart';
import 'services/api_database.dart';
import 'forms.dart';
import 'login_page.dart';
import 'rekap_pemasukan.dart';
import 'landing_page.dart';
import 'admin_login_page.dart';
import 'services/admin_service.dart';
import 'admin_dashboard_page.dart';

const blue = Color(0xff2563eb);
const ink = Color(0xff1e293b);
const green = Color(0xff059669);
const muted = Color(0xff64748b);
const faint = Color(0xff94a3b8);
const red = Color(0xffdc2626);

const tabs = ['Dashboard', 'Kamar', 'Keuangan', 'Penyewa', 'Profil'];

const titles = [
  'KostManager',
  'Kelola Kamar',
  'Keuangan & Tagihan',
  'Data Penyewa',
  'Profil & Pengaturan',
];

const icons = [
  Icons.dashboard_outlined,
  Icons.meeting_room,
  Icons.account_balance_wallet_outlined,
  Icons.groups_outlined,
  Icons.person_outline,
];

const months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String period(DateTime date) => iso(date).substring(0, 7);

String monthLabel(String month) {
  final index = int.parse(month.substring(5)) - 1;
  return '${months[index]} ${month.substring(0, 4)}';
}

String prettyDate(dynamic value) {
  final date = DateTime.tryParse(value.toString());
  if (date == null) return '—';
  return '${date.day} ${months[date.month - 1].substring(0, 3)} ${date.year}';
}

num number(dynamic value) => num.tryParse(value.toString()) ?? 0;

String rp(dynamic value) {
  final digits = number(value).round().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  return 'Rp $formatted';
}

Widget label(String text, [double size = 14, Color color = ink]) {
  return Text(
    text,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
    ),
  );
}

Widget small(String text, [Color color = muted]) {
  return Text(text, style: TextStyle(fontSize: 11, color: color));
}

Widget box(Widget child, {double padding = 14}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xffe9eef4)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    ),
    child: child,
  );
}

Widget stack(List<Widget> children) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 9,
    children: children,
  );
}

Widget across(List<Widget> children) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [for (final child in children) Expanded(child: child)],
  );
}

Widget details(List<Widget> children) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: children,
    ),
  );
}

Widget badge(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withAlpha(19),
      borderRadius: BorderRadius.circular(12),
    ),
    child: label(text, 11, color),
  );
}

Widget tileIcon(Widget child, Color color, {double size = 42}) {
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withAlpha(18),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

Widget roomTag(RowData room, Color color) {
  return tileIcon(
    label("Kamar\n${room['nomor_kamar']}", 12, color),
    color,
    size: 48,
  );
}

Widget paidBadge(RowData row) {
  return row['pembayaran_id'] == null
      ? badge('• Belum Bayar', red)
      : badge('• Lunas', green);
}

Widget command(
  String text,
  IconData icon,
  Color color,
  VoidCallback onTap, {
  bool solid = false,
}) {
  return TextButton.icon(
    onPressed: onTap,
    style: TextButton.styleFrom(
      backgroundColor: solid ? color : color.withAlpha(15),
      foregroundColor: solid ? Colors.white : color,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    icon: Icon(icon, size: 14),
    label: Text(
      text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}

Widget actionIcon(
  IconData icon,
  String title,
  VoidCallback onTap, {
  Color color = faint,
}) {
  return IconButton(
    tooltip: title,
    onPressed: onTap,
    icon: Icon(icon, size: 16, color: color),
    constraints: const BoxConstraints(minWidth: 30, minHeight: 36),
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
  );
}

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KostManager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: blue).copyWith(
          primary: blue,
        ),
        scaffoldBackgroundColor: const Color(0xfff6faff),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      home: const Home(),
    ),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final storage = KostApiDatabase();
  final scaffold = GlobalKey<ScaffoldState>();

  RowData? user;
  List<RowData> rooms = [];
  List<RowData> tenants = [];

  String month = period(DateTime.now());
  String filter = 'Semua';
  String search = '';
  String loadError = '';

  int tab = 0;
  bool register = false;
  bool busy = false;
  bool showLanding = true;
  bool showAdminLogin = false;
  Map<String, dynamic>? adminUser;

  List<RowData> get bills {
    final result = [...tenants];
    result.sort((a, b) {
      int paid(RowData row) => row['pembayaran_id'] == null ? 0 : 1;
      final status = paid(a).compareTo(paid(b));
      if (status != 0) return status;
      return number(a['tanggal_jatuh_tempo'])
          .compareTo(number(b['tanggal_jatuh_tempo']));
    });
    return result;
  }

  List<RowData> get unpaid =>
      bills.where((row) => row['pembayaran_id'] == null).toList();

  num get income =>
      tenants.fold<num>(0, (total, row) => total + number(row['jumlah']));

  num get due =>
      unpaid.fold<num>(0, (total, row) => total + number(row['harga_sewa']));

  int get occupied => rooms.where((room) => room['status'] == 'Terisi').length;

  RowData ifId(RowData? row) => row == null ? {} : {'id': row['id']};

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> reload({String? forMonth}) async {
    final target = forMonth ?? month;
    try {
      final data = await storage.call('state', {'month': target});
      if (!mounted) return;

      setState(() {
        user = data['user'];
        rooms = List<RowData>.from(data['rooms']);
        tenants = List<RowData>.from(data['tenants']);
        month = target;
        loadError = '';
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          loadError = e.toString();
          if (e is DataError && e.status == 401) user = null;
        });
      }
      rethrow;
    }
  }

  Future<void> guard(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      message(e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> go(int next) async {
    await guard(() async {
      final currentMonth = period(DateTime.now());
      if (next == 0 && month != currentMonth) {
        await reload(forMonth: currentMonth);
      }
      if (mounted) setState(() => tab = next);
    });
  }

  Future<bool> confirm(String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Ya, lanjutkan'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> change(
    String action,
    RowData values,
    String question,
  ) async {
    if (!await confirm(question)) return;
    await guard(() async {
      await storage.call(action, values);
      await reload();
    });
  }

  Future<void> logout() async {
    if (!await confirm('Keluar dari KostManager?')) return;
    await guard(() async {
      await storage.call('logout');
      if (!mounted) return;
      setState(() {
        user = null;
        rooms = [];
        tenants = [];
        tab = 0;
        register = false;
        showLanding = true;
        filter = 'Semua';
        search = '';
        month = period(DateTime.now());
        loadError = '';
      });
    });
  }

  Future<void> edit(
    String title,
    String action,
    List<String> fields, {
    RowData initial = const {},
    RowData extra = const {},
    Map<String, Map<String, String>> choices = const {},
    String submit = 'Simpan',
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: EntryForm(
              fields: fields,
              submit: submit,
              initial: initial,
              choices: choices,
              save: (data) async {
                await storage.call(action, {...data, ...extra});
                if (dialog.mounted) Navigator.pop(dialog, true);
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
    if (saved == true && mounted) await guard(() => reload());
  }

  void roomForm([RowData? room]) {
    edit(
      room == null ? 'Tambah Kamar Baru' : 'Edit Kamar',
      'room',
      [
        'nomor_kamar', 'tipe_kamar', 'harga_sewa', 'status',
        'foto_url', 'fasilitas', 'deskripsi',
      ],
      initial: room ?? {},
      extra: ifId(room),
      choices: {
        'status': {'Kosong': 'Kosong (Tersedia)', 'Terisi': 'Terisi'},
      },
      submit: 'Simpan Kamar',
    );
  }

  void tenantForm([RowData? tenant]) {
    if (tenant != null) {
      edit(
        'Edit Data Penyewa',
        'tenant',
        ['nama_penyewa', 'no_hp', 'tanggal_jatuh_tempo'],
        initial: tenant,
        extra: ifId(tenant),
      );
      return;
    }

    final available = {
      for (final room in rooms.where((room) => room['status'] == 'Kosong'))
        room['id'].toString():
            "Kamar ${room['nomor_kamar']} · ${room['tipe_kamar']}",
    };

    if (available.isEmpty) {
      message('Belum ada kamar kosong. Tambahkan kamar terlebih dahulu.');
      return;
    }

    edit(
      'Tambah Penyewa Baru',
      'tenant',
      ['kamar_id', 'nama_penyewa', 'no_hp', 'tanggal_masuk'],
      initial: {'tanggal_masuk': iso(DateTime.now())},
      choices: {'kamar_id': available},
      submit: 'Simpan Penyewa',
    );
  }

  void recordPayment(RowData tenant) {
    edit(
      'Catat Pembayaran Sewa',
      'pay',
      ['jumlah', 'metode_bayar', 'tanggal_bayar'],
      initial: {
        'jumlah': tenant['harga_sewa'],
        'tanggal_bayar': iso(DateTime.now()),
      },
      extra: {...ifId(tenant), 'month': month},
      choices: {
        'metode_bayar': {
          'Transfer Bank': 'Transfer Bank',
          'Tunai / Cash': 'Tunai / Cash',
          'QRIS / E-Wallet': 'QRIS / E-Wallet',
        },
      },
      submit: 'Konfirmasi Lunas',
    );
  }

  Future<void> wa(RowData row, {bool bill = false}) async {
    final phone = row['no_hp']
        .toString()
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp('^0'), '62');

    final greeting = "Halo ${row['nama_penyewa']}";
    final text = bill
        ? "$greeting, tagihan kamar ${row['nomor_kamar']} periode "
            "${monthLabel(month)} sebesar ${rp(row['harga_sewa'])} "
            "jatuh tempo tanggal ${row['tanggal_jatuh_tempo']}. Terima kasih."
        : greeting;

    await guard(() async {
      final opened = await launchUrl(
        Uri.https('wa.me', '/$phone', {'text': text}),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw DataError('WhatsApp tidak dapat dibuka.');
    });
  }

  Future<void> pickMonth() async {
    var year = int.parse(month.substring(0, 4));

    final chosen = await showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Row(
            children: [
              IconButton(
                onPressed: () => update(() => year--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(child: Center(child: label('$year'))),
              IconButton(
                onPressed: () => update(() => year++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          content: Wrap(
            children: [
              for (var i = 0; i < months.length; i++)
                TextButton(
                  onPressed: () {
                    final m = (i + 1).toString().padLeft(2, '0');
                    Navigator.pop(dialog, '$year-$m');
                  },
                  child: Text(months[i]),
                ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null && mounted) {
      await guard(() => reload(forMonth: chosen));
    }
  }

  void notifications() {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Notifikasi Tagihan'),
        content: SingleChildScrollView(
          child: stack([
            if (unpaid.isEmpty)
              small('Semua tagihan bulan ini sudah lunas!'),
            for (final row in unpaid)
              ListTile(
                title: label(
                  "Kamar ${row['nomor_kamar']} · ${row['nama_penyewa']}",
                ),
                subtitle: small(
                  "Jatuh tempo tgl ${row['tanggal_jatuh_tempo']} "
                  "· ${rp(row['harga_sewa'])}",
                ),
                onTap: () {
                  Navigator.pop(dialog);
                  go(2);
                },
              ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget empty(String title, String subtitle) {
    return box(
      Column(
        spacing: 5,
        children: [
          const Icon(Icons.inbox_outlined, size: 32, color: muted),
          label(title),
          small(subtitle),
        ],
      ),
    );
  }

  Widget avatar({bool initial = false, double size = 48}) {
    final name = user!['nama_lengkap'].toString().trim();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: blue,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332563eb),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: initial && name.isNotEmpty
          ? label(name.characters.first.toUpperCase(), 22, Colors.white)
          : const Icon(Icons.person, color: Colors.white),
    );
  }

  Widget auth() {
    if (!register) {
      return LoginPage(
        onLogin: (data) async {
          await storage.call('login', data);
          await reload(forMonth: period(DateTime.now()));
        },
        onRegister: () => setState(() => register = true),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  const Icon(Icons.apartment, color: blue),
                  const SizedBox(width: 8),
                  label('KostManager', 21, blue),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => message(
                      'Masuk dengan username atau email akun pengelola kost.',
                    ),
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: const Text('Bantuan'),
                  ),
                ],
              ),
              box(
                stack([
                  const Center(
                    child: Icon(Icons.apartment_rounded, size: 42, color: blue),
                  ),
                  Center(
                    child: label(
                      register ? 'Daftar Mitra Kost' : 'Selamat Datang',
                      24,
                    ),
                  ),
                  Center(
                    child: badge(
                      register
                          ? 'Registrasikan properti kost Anda'
                          : 'Portal Pengelola & Pemilik Kost',
                      blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  EntryForm(
                    key: ValueKey(register),
                    fields: register
                        ? [
                            'nama_lengkap',
                            'nama_kost',
                            'alamat_kost',
                            'username',
                            'email',
                            'password',
                          ]
                        : ['identity', 'password'],
                    submit: register ? 'Daftar Sekarang' : 'Masuk',
                    save: (data) async {
                      if (register) {
                        await storage.call('register', data);
                        if (mounted) setState(() => register = false);
                        message(
                          'Pendaftaran berhasil. Tunggu persetujuan administrator sebelum login.',
                        );
                      } else {
                        await storage.call('login', data);
                        await reload(forMonth: period(DateTime.now()));
                      }
                    },
                  ),
                  TextButton(
                    onPressed: () => setState(() => register = !register),
                    child: Text(
                      register
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar sekarang',
                    ),
                  ),
                ]),
                padding: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> dashboard() {
    final ratio = rooms.isEmpty ? 0.0 : occupied / rooms.length;

    return [
      box(
        Row(
          children: [
            details([
              label("Halo, ${user!['nama_lengkap']} 👋", 16),
              small(
                "${user!['nama_kost']} · $occupied/${rooms.length} Kamar Terisi",
              ),
            ]),
            tileIcon(const Icon(Icons.apartment, color: blue), blue),
          ],
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          label('Ringkasan Bulan Ini'),
          badge(monthLabel(month), blue),
        ],
      ),
      box(
        stack([
          Row(
            children: [
              Expanded(child: label('TOTAL PENDAPATAN', 10, faint)),
              tileIcon(
                const Icon(Icons.payments, size: 18, color: green),
                green,
                size: 32,
              ),
            ],
          ),
          label(rp(income), 24),
          Row(
            children: [
              Expanded(
                child: small(
                  '● ${tenants.length - unpaid.length} dari '
                  '${tenants.length} penyewa lunas',
                  green,
                ),
              ),
              InkWell(
                onTap: () => go(2),
                child: label('Detail →', 11, blue),
              ),
            ],
          ),
        ]),
      ),
      across([
        box(
          stack([
            label('OKUPANSI', 10, faint),
            label('${(ratio * 100).round()}%', 24),
            LinearProgressIndicator(
              value: ratio,
              borderRadius: BorderRadius.circular(4),
            ),
            small('$occupied Terisi      ${rooms.length - occupied} Kosong'),
          ]),
        ),
        box(
          stack([
            label('PERLU DITAGIH', 10, red),
            label(rp(due), 20),
            small('${unpaid.length} Kamar · Belum bayar', red),
          ]),
        ),
      ]),
      label('Aksi Cepat'),
      across([
        for (final item in [
          (2, 'Catat Bayar', Icons.wallet, blue),
          (3, 'Tambah Tamu', Icons.person_add, Colors.lightBlue),
          (2, 'Pengingat WA', Icons.chat, green),
          (1, 'Cek Kamar', Icons.meeting_room, Colors.indigo),
        ])
          InkWell(
            onTap: () => go(item.$1),
            child: box(
              SizedBox(
                height: 75,
                child: Column(
                  children: [
                    tileIcon(
                      Icon(item.$3, color: item.$4, size: 19),
                      item.$4,
                      size: 36,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              padding: 7,
            ),
          ),
      ]),
      Row(
        children: [
          label('Jatuh Tempo & Tagihan'),
          const SizedBox(width: 5),
          badge('${bills.length}', blue),
          const Spacer(),
          InkWell(
            onTap: () => go(2),
            child: label('Lihat Semua', 11, blue),
          ),
        ],
      ),
      if (bills.isEmpty)
        empty('Belum Ada Tagihan', 'Tambahkan data penyewa terlebih dahulu.'),
      for (final row in bills)
        InkWell(
          onTap: () => go(2),
          child: box(
            Row(
              spacing: 8,
              children: [
                badge("Kamar ${row['nomor_kamar']}", muted),
                details([
                  label(row['nama_penyewa'], 12),
                  small(
                    "Jatuh tempo tgl ${row['tanggal_jatuh_tempo']} "
                    "· ${rp(row['harga_sewa'])}",
                  ),
                ]),
                paidBadge(row),
              ],
            ),
            padding: 10,
          ),
        ),
    ];
  }

  List<Widget> roomPage() {
    final list = rooms.where(
      (room) => filter == 'Semua' || room['status'] == filter,
    );
    final counts = {
      'Semua': rooms.length,
      'Kosong': rooms.length - occupied,
      'Terisi': occupied,
    };

    return [
      across([
        for (final item in [
          ('Total', rooms.length, ink),
          ('Terisi', occupied, blue),
          ('Kosong', rooms.length - occupied, green),
        ])
          box(
            Column(
              spacing: 6,
              children: [
                label(item.$1.toUpperCase(), 10, item.$3),
                label('${item.$2}', 20, item.$3),
              ],
            ),
          ),
      ]),
      box(
        across([
          for (final name in counts.keys)
            InkWell(
              onTap: () => setState(() => filter = name),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: filter == name ? blue : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: label(
                  '$name (${counts[name]})',
                  11,
                  filter == name ? Colors.white : muted,
                ),
              ),
            ),
        ]),
        padding: 5,
      ),
      if (list.isEmpty)
        empty('Belum Ada Data Kamar', 'Gunakan tombol + Kamar untuk menambah kamar.'),
      for (final room in list)
        box(
          Row(
            spacing: 7,
            children: [
              roomTag(room, room['status'] == 'Terisi' ? blue : green),
              details([
                Wrap(
                  spacing: 5,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    label(room['tipe_kamar'], 12),
                    InkWell(
                      onTap: () => change(
                        'status',
                        {
                          'id': room['id'],
                          'status': room['status'] == 'Kosong' ? 'Terisi' : 'Kosong',
                        },
                        'Ubah status kamar?',
                      ),
                      child: badge(
                        "• ${room['status']} ↔",
                        room['status'] == 'Kosong' ? green : blue,
                      ),
                    ),
                  ],
                ),
                small("${rp(room['harga_sewa'])} / bulan"),
              ]),
              actionIcon(Icons.edit_outlined, 'Edit kamar', () => roomForm(room)),
              actionIcon(
                Icons.delete,
                'Hapus kamar',
                () => change(
                  'delete_room',
                  ifId(room),
                  "Hapus kamar ${room['nomor_kamar']}?",
                ),
              ),
            ],
          ),
          padding: 12,
        ),
    ];
  }

  List<Widget> tenantPage() {
    final list = tenants.where((row) {
      final text = "${row['nama_penyewa']} ${row['nomor_kamar']}";
      return text.toLowerCase().contains(search.toLowerCase());
    });

    return [
      TextFormField(
        initialValue: search,
        style: const TextStyle(fontSize: 12),
        decoration: const InputDecoration(
          isDense: true,
          prefixIcon: Icon(Icons.search, size: 18),
          hintText: 'Cari nama penyewa atau nomor kamar...',
        ),
        onChanged: (value) => setState(() => search = value),
      ),
      if (list.isEmpty)
        empty(
          search.isEmpty ? 'Belum Ada Penyewa Aktif' : 'Penyewa tidak ditemukan',
          'Tambahkan penyewa atau sesuaikan pencarian.',
        ),
      for (final tenant in list)
        box(
          Row(
            spacing: 4,
            children: [
              roomTag(tenant, blue),
              const SizedBox(width: 4),
              details([
                label(tenant['nama_penyewa'], 14),
                small("☏ ${tenant['no_hp']}", green),
                small(
                  "Jatuh tempo tgl ${tenant['tanggal_jatuh_tempo']} "
                  "· ${rp(tenant['harga_sewa'])}/bln",
                ),
              ]),
              actionIcon(
                Icons.chat_outlined,
                'WhatsApp',
                () => wa(tenant),
                color: green,
              ),
              actionIcon(
                Icons.edit_outlined,
                'Edit penyewa',
                () => tenantForm(tenant),
              ),
              actionIcon(
                Icons.logout,
                'Checkout',
                () => change(
                  'checkout',
                  ifId(tenant),
                  "Checkout ${tenant['nama_penyewa']}?",
                ),
              ),
            ],
          ),
          padding: 12,
        ),
    ];
  }

  Widget billingCard(RowData row) {
    final paid = row['pembayaran_id'] != null;
    final color = paid ? green : red;

    return box(
      stack([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            roomTag(row, color),
            details([
              label(row['nama_penyewa'], 12),
              label(rp(paid ? row['jumlah'] : row['harga_sewa']), 12),
              small(
                paid
                    ? "Dibayar ${prettyDate(row['tanggal_bayar'])} "
                        "(${row['metode_bayar']})"
                    : "Jatuh tempo tgl ${row['tanggal_jatuh_tempo']} "
                        "${monthLabel(month)}",
                color,
              ),
            ]),
            paidBadge(row),
          ],
        ),
        const Divider(height: 1, color: Color(0xfff1f5f9)),
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            spacing: 7,
            children: [
              if (paid)
                command(
                  'Batalkan Lunas',
                  Icons.undo,
                  muted,
                  () => change(
                    'cancel',
                    {'id': row['pembayaran_id']},
                    'Batalkan status lunas?',
                  ),
                )
              else ...[
                command('Ingatkan WA', Icons.chat_outlined, green,
                    () => wa(row, bill: true)),
                command('Catat Bayar', Icons.check, blue,
                    () => recordPayment(row), solid: true),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  List<Widget> finance() {
    return [
      across([
        for (final item in [
          ('Sudah Masuk', income, '${tenants.length - unpaid.length} Kamar Lunas', green),
          ('Perlu Ditagih', due, '${unpaid.length} Kamar Belum Bayar', red),
        ])
          box(
            stack([
              label(item.$1.toUpperCase(), 10, item.$4),
              label(rp(item.$2), 19),
              small(item.$3, item.$4),
            ]),
          ),
      ]),
      command('Rekap Pemasukan', Icons.bar_chart_rounded, blue, () {
        showDialog<void>(
          context: context,
          builder: (_) => RekapPemasukan(storage: storage, bulanAwal: month),
        );
      }),
      label('Tagihan Periode ${monthLabel(month)}'),
      if (bills.isEmpty)
        empty('Belum Ada Tagihan', 'Tambahkan data penyewa terlebih dahulu.'),
      for (final row in bills) billingCard(row),
    ];
  }

  Widget identityField(String title, String key) {
    final value = user![key]?.toString().trim() ?? '';

    return stack([
      small(title, ink),
      Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xfff8fafc),
          border: Border.all(color: const Color(0xffe8edf4)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: small(
          value.isEmpty ? 'Belum diisi' : value,
          ink,
        ),
      ),
    ]);
  }

  List<Widget> profile() {
    return [
      box(
        Row(
          spacing: 14,
          children: [
            avatar(initial: true, size: 55),
            details([
              label(user!['nama_lengkap'], 16),
              label(user!['nama_kost'], 12, blue),
              small("Mitra sejak ${prettyDate(user!['created_at'])}"),
            ]),
          ],
        ),
        padding: 20,
      ),
      box(
        stack([
          Row(
            children: [
              const Icon(Icons.apartment, size: 18, color: blue),
              const SizedBox(width: 7),
              label('Identitas Pemilik & Properti'),
            ],
          ),
          identityField('Nama Lengkap Pemilik', 'nama_lengkap'),
          identityField('Nama Properti Kost', 'nama_kost'),
          identityField('Alamat Kost', 'alamat_kost'),
          identityField('Kontak Kost (publik)', 'kontak_kost'),
          across([
            identityField('Username', 'username'),
            identityField('Email', 'email'),
          ]),
          command(
            'Edit Profil',
            Icons.edit_outlined,
            blue,
            () => edit(
              'Edit Profil',
              'profile',
              [
                'nama_lengkap',
                'nama_kost',
                'alamat_kost',
                'kontak_kost',
                'username',
                'email',
              ],
              initial: user!,
            ),
          ),
        ]),
        padding: 18,
      ),
      box(
        stack([
          Row(
            children: [
              const Icon(Icons.shield_outlined, size: 18, color: green),
              const SizedBox(width: 7),
              label('Keamanan & Kata Sandi'),
            ],
          ),
          small('Kata sandi akun disimpan dalam bentuk hash.'),
          command(
            'Ubah Sandi',
            Icons.key,
            muted,
            () => edit(
              'Ubah Kata Sandi',
              'password',
              ['sandi_lama', 'sandi_baru', 'konfirmasi_sandi'],
            ),
          ),
        ]),
        padding: 18,
      ),
    ];
  }

  Widget drawer() {
    const menu = [
      'Dashboard',
      'Kelola Kamar',
      'Laporan Keuangan',
      'Data Penyewa',
      'Pengaturan Profil',
    ];

    const menuIcons = [
      Icons.grid_view,
      Icons.meeting_room,
      Icons.wallet,
      Icons.groups,
      Icons.settings,
    ];

    return Drawer(
      width: 288,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color(0xfff8fafc),
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 10,
                children: [
                  avatar(),
                  details([
                    label(user!['nama_lengkap']),
                    label(user!['nama_kost'], 11, blue),
                    badge('• Pemilik Kost', green),
                  ]),
                  actionIcon(
                    Icons.close,
                    'Tutup menu',
                    () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: label('NAVIGASI UTAMA', 10, faint),
                  ),
                  for (final i in [0, 1, 3, 2, 4])
                    ListTile(
                      dense: true,
                      selected: tab == i,
                      selectedTileColor: blue.withAlpha(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        menuIcons[i],
                        size: 19,
                        color: tab == i ? blue : faint,
                      ),
                      title: label(menu[i], 12, tab == i ? blue : muted),
                      onTap: () {
                        Navigator.pop(context);
                        go(i);
                      },
                    ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              color: const Color(0xfff8fafc),
              padding: const EdgeInsets.all(16),
              child: command(
                'Keluar dari Akun (Logout)',
                Icons.logout,
                red,
                () {
                  Navigator.pop(context);
                  logout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget adminDashboard() {
  return AdminDashboardPage(
    admin: adminUser!,
    onLogout: () async {
      try {
        await AdminService.logout();
      } catch (e) {
        if (mounted) {
          message('Sesi lokal dihapus. Logout server gagal.');
        }
      } finally {
        if (mounted) {
          setState(() {
            adminUser = null;
            showAdminLogin = false;
            showLanding = true;
            register = false;
          });
        }
      }
    },
  );
}

@override
Widget build(BuildContext context) {
  if (adminUser != null) {
    return adminDashboard();
  }

  if (user == null && showAdminLogin) {
    return AdminLoginPage(
      onBack: () {
        setState(() {
          showAdminLogin = false;
          showLanding = true;
        });
      },
      onLogin: (data) async {
        final result = await AdminService.login(
          identity: data['identity'].toString().trim(),
          password: data['password'].toString(),
        );

        if (!mounted) return;

        setState(() {
          adminUser = result;
          showAdminLogin = false;
        });
      },
    );
  }

  if (user == null && showLanding) {

    return LandingPage(
      onOwnerLogin: () {
        setState(() {
          showLanding = false;
          register = false;
        });
      },
      onRegister: () {
        setState(() {
          showLanding = false;
          register = true;
        });
      },
      onAdminLogin: () {
        setState(() {
          showLanding = false;
          showAdminLogin = true;
        });
      },
    );
  }

  return ColoredBox(
    color: const Color(0xffe5e7f0),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: user == null
            ? Column(
                children: [
                  SafeArea(
                    bottom: false,
                    child: Material(
                      color: Colors.white,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              showLanding = true;
                              register = false;
                            });
                          },
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Kembali ke Beranda'),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: auth()),
                ],
              )
            : buildOwnerPage(context),
      ),
    ),
  );
}

Widget buildOwnerPage(BuildContext context) {

    final page = [dashboard, roomPage, finance, tenantPage, profile][tab];

    final subtitle = switch (tab) {
      0 => 'Dashboard Pengelola',
      4 => 'Kelola akun dan identitas properti',
      _ => user!['nama_kost'].toString(),
    };

    return Scaffold(
      key: scaffold,
      drawer: drawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () {
            if (tab == 0) {
              scaffold.currentState?.openDrawer();
            } else {
              go(0);
            }
          },
          icon: tileIcon(
            Icon(
              tab == 0 ? Icons.person : Icons.arrow_back,
              size: 19,
              color: tab == 0 ? blue : ink,
            ),
            tab == 0 ? blue : muted,
            size: 36,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [label(titles[tab]), small(subtitle)],
        ),
        actions: [
          if (tab == 0)
            IconButton(
              tooltip: 'Notifikasi',
              onPressed: notifications,
              icon: Badge(
                isLabelVisible: unpaid.isNotEmpty,
                label: Text('${unpaid.length}'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          if (tab == 1)
            command('Kamar', Icons.add, blue, () => roomForm(), solid: true),
          if (tab == 3)
            command('Penyewa', Icons.person_add, blue,
                () => tenantForm(), solid: true),
          if (tab == 2)
            command(monthLabel(month), Icons.calendar_today_outlined,
                blue, pickMonth),
          if (tab == 4)
            command('Keluar', Icons.logout, red, logout),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => guard(() => reload()),
          child: ListView(
            key: ValueKey(tab),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (busy) const LinearProgressIndicator(),
              if (loadError.isNotEmpty)
                TextButton(
                  onPressed: () => guard(() => reload()),
                  child: Text('$loadError · Coba lagi'),
                ),
              for (final widget in page())
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: widget,
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: blue,
        unselectedItemColor: muted,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        currentIndex: tab,
        onTap: go,
        items: [
          for (var i = 0; i < tabs.length; i++)
            BottomNavigationBarItem(icon: Icon(icons[i]), label: tabs[i]),
        ],
      ),
    );
  }
}