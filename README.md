# MANGADA UM BUTON — Starter

Fondasi awal aplikasi pembelajaran interaktif berbasis GitHub Pages + Supabase.

## File
- `index.html`, `style.css`, `app.js`: antarmuka awal mahasiswa dan dosen/admin.
- `sw.js`, `manifest.webmanifest`: fondasi PWA/offline.
- `supabase/schema.sql`: skema database, RLS, dan validasi gerbang mahasiswa.

## Deploy GitHub Pages
1. Buat repository baru bernama `mangada-um-buton`.
2. Unggah seluruh isi folder ini ke root repository.
3. Buka Settings → Pages.
4. Pilih Deploy from a branch → `main` → `/ (root)` → Save.
5. Tunggu GitHub Pages menerbitkan alamat situs.

## Supabase
1. Buat project baru bernama `mangada-um-buton`.
2. Buka SQL Editor dan jalankan `supabase/schema.sql`.
3. Salin Project URL dan publishable/anon key dari Project Settings → API.
4. Isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` pada `app.js`.
5. Buat akun admin melalui Authentication → Users.
6. Tambahkan profil admin pada tabel `profiles` dengan role `admin` menggunakan SQL Editor.
7. Tambahkan mata kuliah, kelas, dan mahasiswa melalui tabel yang disediakan.

## Catatan keamanan dan tahap berikutnya
- Jangan pernah menaruh `service_role` key di JavaScript/browser.
- Validasi mahasiswa dilakukan melalui RPC `student_gate` di database.
- Akun admin memakai Supabase Auth; akses tabel dilindungi RLS.
- Starter ini belum merupakan sistem produksi lengkap. Fitur CRUD admin, unggah materi/tugas, penilaian, laporan DOCX/PDF/XLSX, dan antrean sinkronisasi offline perlu dibangun dan diuji pada tahap berikutnya.
- Offline pada tahap ini baru mencakup app shell. Data aktivitas dan pengiriman belum disinkronkan offline.
