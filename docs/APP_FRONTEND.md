# Frontend application

Aplikasi statis berada di `app/`. Root `index.html` mengarahkan pengunjung ke `app/`, cocok untuk GitHub Pages yang menerbitkan root repository. Supabase JS dimuat dari jsDelivr CDN.

Frontend memakai Supabase Auth dan Data API dengan anon/publishable key. Otorisasi wajib ditegakkan oleh Row Level Security dan Edge Function. Jangan mengandalkan penyembunyian tombol sebagai kontrol akses.
