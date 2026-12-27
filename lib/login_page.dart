import 'package:flutter/material.dart';
import 'password_reset_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin, required this.onRegister});
  final Future<void> Function(Map<String, dynamic>) onLogin;
  final VoidCallback onRegister;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const blue = Color(0xff2563eb);
  static const ink = Color(0xff1e293b);
  static const muted = Color(0xff64748b);
  final form = GlobalKey<FormState>();
  final identity = TextEditingController();
  final password = TextEditingController();
  bool visible = false, remember = false, busy = false;
  String error = '';
  @override
  void dispose() {
    identity.dispose();
    password.dispose();
    super.dispose();
  }
  void info(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() { busy = true; error = ''; });
    try {
      await widget.onLogin({'identity': identity.text.trim(), 'password': password.text});
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  Future<void> openPasswordReset() async {
    if (busy) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PasswordResetPage(initialIdentity: identity.text.trim())),
    );
    if (!mounted || result != true) return;
    password.clear();
    setState(() => error = '');
    info('Kata sandi berhasil diperbarui. Silakan login dengan kata sandi baru.');
  }
  Widget logo({bool header = false}) => Container(
    width: header ? 32 : 48, height: header ? 46 : 60,
    decoration: BoxDecoration(color: header ? blue : const Color(0xffeff6ff), borderRadius: BorderRadius.circular(15)),
    child: Icon(Icons.apartment_rounded, color: header ? Colors.white : blue, size: header ? 23 : 29),
  );
  Widget field(TextEditingController controller, String hint, IconData icon, {bool secret = false}) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xffe5e7eb)));
    return TextFormField(
      controller: controller, obscureText: secret && !visible,
      style: const TextStyle(fontSize: 13),
      textInputAction: secret ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: secret ? (_) => submit() : null,
      validator: (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
      decoration: InputDecoration(
        hintText: hint, hintStyle: const TextStyle(fontSize: 12, color: Color(0xff9ca3af)),
        prefixIcon: Icon(icon, size: 19, color: const Color(0xff94a3b8)),
        suffixIcon: secret ? IconButton(onPressed: () => setState(() => visible = !visible), icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: muted)) : null,
        isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
        border: border, enabledBorder: border,
      ),
    );
  }
  Widget link(String text, VoidCallback action) => InkWell(onTap: action, child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Text(text, style: const TextStyle(color: Color(0xff315b9b), fontSize: 11, fontWeight: FontWeight.w600))));
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xffeef2f7),
    body: SafeArea(child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 22),
      child: ConstrainedBox(constraints: BoxConstraints(minHeight: (constraints.maxHeight - 50).clamp(0.0, double.infinity).toDouble()),
        child: IntrinsicHeight(child: Column(children: [
          Row(children: [logo(header: true), const SizedBox(width: 9), const Text('KostManager', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xff19376d))), const Spacer(),
            OutlinedButton.icon(onPressed: () => info('Masuk dengan username atau email akun pengelola kost.'), icon: const Icon(Icons.headset_mic_outlined, size: 14), label: const Text('Bantuan', style: TextStyle(fontSize: 12)), style: OutlinedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ink, side: const BorderSide(color: Color(0xffdce2e9)), padding: const EdgeInsets.symmetric(horizontal: 12), minimumSize: const Size(0, 34), shape: const StadiumBorder()))]),
          const Spacer(), const SizedBox(height: 24),
          Container(width: double.infinity, padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
            child: Form(key: form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: logo()), const SizedBox(height: 14),
              const Text('Selamat Datang', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: ink)), const SizedBox(height: 7),
              Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xffeff6ff), borderRadius: BorderRadius.circular(20)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.shield_outlined, size: 13, color: blue), SizedBox(width: 5), Flexible(child: Text('Portal Pengelola & Pemilik Kost', style: TextStyle(fontSize: 11, color: Color(0xff315b9b))))]))),
              const SizedBox(height: 10), const Text('Kelola data kamar, tagihan penyewa, dan keuangan\ndalam satu pintu.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.7, color: muted)),
              const SizedBox(height: 24), const Text('Username atau Email', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ink)), const SizedBox(height: 5),
              field(identity, 'nama@pemilikkost.com atau admin_kost', Icons.mail_outline), const SizedBox(height: 12),
              Row(children: [const Expanded(child: Text('Password / Kata Sandi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ink))), link('Lupa Sandi?', openPasswordReset)]),
              field(password, 'Masukkan kata sandi akun', Icons.lock, secret: true),
              Row(children: [SizedBox(width: 22, height: 40, child: Checkbox(value: remember, onChanged: (v) { setState(() => remember = v ?? false); if (remember) info('Penyimpanan sesi belum tersedia.'); }, visualDensity: VisualDensity.compact)), const SizedBox(width: 6), const Text('Ingat Saya di perangkat ini', style: TextStyle(fontSize: 11, color: ink))]),
              if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(error, style: const TextStyle(color: Colors.red, fontSize: 12))),
              FilledButton(onPressed: busy ? null : submit, style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(46), elevation: 3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text(busy ? 'Memproses…' : 'Masuk ke Sistem', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), const SizedBox(width: 8), const Icon(Icons.login, size: 17)])),
              const SizedBox(height: 19), const Divider(color: Color(0xfff1f5f9)), const SizedBox(height: 8),
              Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [const Text('Belum mendaftarkan properti kost Anda? ', style: TextStyle(fontSize: 11, color: muted)), link('Daftar Sebagai Mitra', widget.onRegister)]),
            ]))),
          const SizedBox(height: 24), const Spacer(),
          const Text('© 2026 KostManager • Manajemen Kost Lebih Rapi & Mudah', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xff94a3b8))),
          const SizedBox(height: 5), Wrap(alignment: WrapAlignment.center, spacing: 12, children: [const Text('v1.0.0', style: TextStyle(fontSize: 10, color: muted)), link('Privasi', () => info('Informasi privasi belum tersedia.')), link('Syarat', () => info('Syarat penggunaan belum tersedia.'))]),
        ])),
      ),
    ))),
  );
}
