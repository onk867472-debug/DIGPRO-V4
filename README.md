# ASN DIGITAL PRO V4.3 — APP + SUPABASE BACKEND FOUNDATION

Paket ini menyertakan **frontend aplikasi** dan fondasi backend Supabase. Ini bukan sistem produksi yang telah disahkan atau terhubung dengan SI-SENSI. Terapkan lebih dahulu pada proyek staging milik/atas izin instansi.

## Struktur utama
- `index.html` — pengarah ke aplikasi.
- `app/index.html` — halaman aplikasi.
- `app/assets/styles.css` — tampilan responsif desktop/ponsel.
- `app/js/app.js` — koneksi Supabase, login, profil, lokasi, GPS, dan pemanggilan validasi presensi.
- `supabase/migrations/` — skema database dan Row Level Security.
- `supabase/functions/attendance-validate/` — validasi presensi di server.
- `supabase/functions/sisensi-adapter/` — stub konektor SI-SENSI yang nonaktif.
- `.github/workflows/deploy.yml` — pemeriksaan file, sintaks JavaScript, dan deploy frontend ke GitHub Pages.

## Fitur frontend
1. Dashboard.
2. Konfigurasi URL Supabase dan anon/publishable key.
3. Login Supabase Auth email/password.
4. Pembacaan profil akun.
5. Daftar lokasi kerja sesuai RLS.
6. Form tambah lokasi (akses ditentukan RLS/database).
7. Pengambilan koordinat GPS perangkat.
8. Presensi masuk/pulang melalui Edge Function `attendance-validate`.
9. Tampilan respons validasi server.

## A. Upload ke GitHub
1. Buat repository baru.
2. Ekstrak ZIP ini.
3. Unggah **seluruh isi folder proyek** ke root repository. Pastikan `index.html`, `app/`, `supabase/`, dan `.github/` terlihat di halaman utama repository.
4. Gunakan branch `main` atau `master`.
5. Buka tab **Actions**. Workflow akan memeriksa file dan menerbitkan frontend.
6. Jika diperlukan, buka **Settings → Pages → Build and deployment**, pilih **GitHub Actions**.

## B. Siapkan Supabase (staging dahulu)
1. Buat proyek Supabase milik/atas izin instansi.
2. Instal Supabase CLI dan Docker.
3. Dari root repository jalankan:

```bash
supabase login
supabase link --project-ref PROJECT_REF_ANDA
supabase db push
supabase functions deploy attendance-validate
```

4. Pastikan Edge Function memiliki secrets `SUPABASE_URL`, `SUPABASE_ANON_KEY`, dan `SUPABASE_SERVICE_ROLE_KEY`. Service role hanya boleh berada di server/secret manager Supabase, **jangan pernah dimasukkan ke frontend atau repository**.
5. Buka situs aplikasi, pilih **Koneksi & Akun**, masukkan Project URL dan anon/publishable key.
6. Buat akun Auth untuk pengujian. Admin database berwenang harus membuat `agencies`, `org_units` (bila diperlukan), dan `profiles` dengan `user_id` sama dengan Auth user. Jangan membuka pendaftaran admin publik.
7. Tambahkan titik kerja dengan akun admin yang memiliki role sesuai RLS.
8. Uji login, daftar lokasi, GPS, dan presensi.

## C. Ketentuan penting
- GitHub Pages hanya meng-host frontend statis. Database dan validasi berjalan di Supabase.
- Radius, jam kerja, toleransi akurasi, dan keterlambatan harus ditetapkan instansi; nilai contoh bukan aturan resmi Pemkab atau SI-SENSI.
- GPS browser adalah sinyal lokasi, bukan bukti identitas atau jaminan anti-spoofing.
- Sebelum data ASN nyata digunakan, lakukan audit RLS, uji akses lintas OPD, audit keamanan, backup/restore, uji beban, dan persetujuan pejabat berwenang.
- SI-SENSI belum terintegrasi. Konektor memerlukan dokumentasi API resmi, persetujuan tertulis, dan kredensial dari pengelola.

## Status
Frontend dan backend foundation tersedia untuk pengujian teknis. Belum layak disebut sistem produksi siap operasional sampai deployment, konfigurasi organisasi, audit keamanan, dan persetujuan resmi selesai.
