# GitHub Actions

Workflow `.github/workflows/deploy.yml` memeriksa struktur frontend/backend, sintaks JavaScript, dan pola private service key, lalu menerbitkan situs statis ke GitHub Pages. Workflow ini tidak menerapkan migrasi atau men-deploy Edge Functions; gunakan Supabase CLI untuk operasi backend setelah konfigurasi project dan secrets tersedia.
