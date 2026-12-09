# KostManager untuk Chrome

Ekstrak ZIP, buka folder kostmanager_chrome di VS Code, dan jalankan perintah berikut di terminal PowerShell.

```powershell
.\jalankan_chrome.bat
```

Skrip mengunduh dependensi, menyiapkan SQLite WebAssembly serta worker, lalu membuka Chrome. Gunakan koneksi internet saat penyiapan pertama. Proyek menggunakan Dart 3.12 atau lebih baru. Tekan q di terminal untuk menghentikan aplikasi.

Untuk menjalankan langkahnya satu per satu:

```powershell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port=8080
```

Pilih Daftar sekarang, buat akun uji, masuk, lalu tambahkan satu kamar. Muat ulang tab dan masuk kembali untuk memeriksa kamar yang disimpan. SQLite menyimpan data melalui IndexedDB pada profil browser dan alamat situs tersebut. Untuk demonstrasi lintas sesi dengan profil Chrome sehari-hari, setelah setup jalankan `flutter run -d web-server --web-port=8080` dan buka http://localhost:8080 di jendela Chrome biasa pada profil yang sama.

Skema tabel users, kamar, penyewa, dan pembayaran berada di assets/schema.sql. Kueri dan transaksi berada di lib/database.dart.
