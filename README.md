# ASN DIGITAL PRO V4.3 — Production Backend Foundation

Fondasi backend Supabase untuk aplikasi presensi ASN. Paket ini **belum merupakan sistem produksi yang telah disahkan/dihosting** dan **belum terhubung ke SI-SENSI**. Terapkan di proyek Supabase milik instansi, lakukan audit keamanan, uji beban, dan verifikasi kebijakan sebelum dipakai untuk data ASN nyata.

## Modul
- Auth Supabase dan profil/role berbasis instansi.
- Struktur OPD/unit kerja dan penempatan ASN.
- Titik kerja, jadwal, serta kebijakan geofence yang dapat dikonfigurasi.
- Edge Function validasi presensi di server (Haversine + batas akurasi + timestamp).
- Event presensi, permohonan koreksi, persetujuan, dan audit log.
- Adapter SI-SENSI berupa stub aman; tidak melakukan scraping, login otomatis, atau mengakses endpoint privat.

## Struktur
- `supabase/migrations/` — skema, indeks, RLS, trigger audit.
- `supabase/functions/attendance-validate/` — validasi presensi server-side.
- `supabase/functions/sisensi-adapter/` — kerangka integrasi resmi.
- `docs/` — deployment, keamanan, dan syarat integrasi.

## Mulai
1. Buat proyek Supabase milik/atas izin instansi.
2. Instal Supabase CLI dan Docker sesuai dokumentasi resmi.
3. Jalankan `supabase login`, `supabase link --project-ref <PROJECT_REF>`.
4. Periksa migrasi, lalu `supabase db push` pada proyek **staging** terlebih dahulu.
5. Deploy function: `supabase functions deploy attendance-validate`.
6. Set secrets yang diperlukan; jangan commit `.env` atau `service_role` key.
7. Buat profil admin pertama melalui prosedur onboarding terkontrol (lihat `docs/DEPLOYMENT.md`).
8. Uji RLS dengan akun dari OPD berbeda sebelum mengimpor data.

## Batasan penting
- Radius, jam kerja, toleransi akurasi, dan aturan keterlambatan adalah konfigurasi instansi. Nilai awal tidak ditetapkan sebagai aturan Pemkab atau SI-SENSI.
- GPS browser/ponsel adalah sinyal lokasi, bukan bukti identitas atau jaminan anti-spoofing. Untuk keputusan kepegawaian perlu prosedur verifikasi, audit, dan mekanisme keberatan.
- SI-SENSI hanya dapat diintegrasikan dengan API/dokumen resmi, persetujuan tertulis, dan kredensial yang diberikan pengelola. Tanpa itu, konektor tetap nonaktif.
