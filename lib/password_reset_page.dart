import 'package:flutter/material.dart';
import 'services/password_reset_service.dart';

class PasswordResetPage extends StatefulWidget {
  const PasswordResetPage({super.key, this.initialIdentity = ''});
  final String initialIdentity;

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  static const blue = Color(0xff2563eb);
  final form = GlobalKey<FormState>();
  late final identity = TextEditingController(text: widget.initialIdentity);
  final code = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool redeem = false;
  bool busy = false;
  bool visible = false;
  String message = '';
  String error = '';

  @override
  void dispose() {
    identity.dispose();
    code.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  void switchMode(bool value) {
    if (busy) return;
    setState(() {
      redeem = value;
      error = '';
      message = '';
      form.currentState?.reset();
      code.clear();
      password.clear();
      confirmation.clear();
      visible = false;
    });
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = '';
      message = '';
    });
    try {
      if (redeem) {
        await PasswordResetService.complete(
          code: code.text,
          password: password.text,
          confirmation: confirmation.text,
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        final result = await PasswordResetService.request(identity.text);
        if (!mounted) return;
        setState(() => message = result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(TextEditingController controller, String label, {
    bool secret = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !busy,
      obscureText: secret && !visible,
      autocorrect: false,
      enableSuggestions: !secret,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: validator ?? (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff1f5fb),
      appBar: AppBar(
        title: const Text('Lupa Kata Sandi'),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.lock_reset, size: 54, color: blue),
                        const SizedBox(height: 12),
                        Text(
                          redeem ? 'Buat Kata Sandi Baru' : 'Pulihkan Akun',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          redeem
                            ? 'Masukkan kode reset yang diberikan administrator setelah identitas Anda diverifikasi. Kode berlaku 15 menit.'
                            : 'Ajukan pemulihan akun pemilik kost. Setelah mengajukan, hubungi administrator melalui jalur komunikasi yang telah dikenal untuk verifikasi identitas.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xff64748b), height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        if (!redeem) ...[
                          field(identity, 'Username atau Email', validator: (v) {
                            final value = v?.trim() ?? '';
                            return value.isEmpty || value.length > 255 ? 'Masukkan identitas akun yang valid.' : null;
                          }),
                        ] else ...[
                          field(code, 'Kode Reset', validator: (v) =>
                            RegExp(r'^[a-fA-F0-9]{32}$').hasMatch(v?.trim() ?? '')
                              ? null : 'Masukkan kode reset 32 karakter.'),
                          const SizedBox(height: 14),
                          field(password, 'Kata Sandi Baru', secret: true, validator: (v) {
                            final value = v ?? '';
                            return value.length < 8 || value.length > 128 || value.trim().isEmpty
                                ? 'Kata sandi harus 8–128 karakter.' : null;
                          }),
                          const SizedBox(height: 14),
                          field(confirmation, 'Konfirmasi Kata Sandi', secret: true, validator: (v) =>
                              v == password.text && v!.isNotEmpty ? null : 'Konfirmasi kata sandi tidak sama.'),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Tampilkan kata sandi'),
                            value: visible,
                            onChanged: busy ? null : (v) => setState(() => visible = v ?? false),
                          ),
                        ],
                        if (message.isNotEmpty) Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(message, style: const TextStyle(color: Color(0xff047857))),
                        ),
                        if (error.isNotEmpty) Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(error, style: const TextStyle(color: Colors.red)),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(46),
                          ),
                          onPressed: busy ? null : submit,
                          child: Text(busy ? 'Memproses…' : redeem ? 'Simpan Kata Sandi Baru' : 'Ajukan Permintaan Reset'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: busy ? null : () => switchMode(!redeem),
                          child: Text(redeem ? 'Ajukan permintaan reset' : 'Sudah mendapat kode reset?'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
