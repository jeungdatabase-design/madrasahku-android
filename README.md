# Madrasahku Android

Aplikasi manajemen lembaga pendidikan untuk SD/MI, SMP/MTs, SMA/MA, SMK, dan satuan pendidikan lainnya.

## Teknologi
- Flutter (Android)
- Supabase Auth + PostgreSQL + Row Level Security
- GitHub Actions untuk build APK

## Backend Development
- Supabase project: `madrasahku-dev`
- Region: Singapore (`ap-southeast-1`)
- Project ref: `togptodcwjwxqyytuirz`
- API URL: `https://togptodcwjwxqyytuirz.supabase.co`

Jangan pernah memasukkan Supabase secret/service-role key ke aplikasi Android atau repository. Aplikasi klien hanya menggunakan publishable key; akses data dibatasi oleh RLS.

## Menjalankan secara lokal

Pastikan Flutter SDK sudah terpasang, lalu:

```bash
flutter create --platforms=android --org id.madrasahku .
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://togptodcwjwxqyytuirz.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

## Build APK lewat GitHub Actions

Tambahkan dua GitHub Actions repository secrets:
- `MADRASAHKU_SUPABASE_URL` = URL proyek Supabase
- `MADRASAHKU_SUPABASE_PUBLISHABLE_KEY` = publishable key proyek Supabase

Kemudian jalankan workflow **Build Android APK** dari tab Actions. APK release akan tersedia sebagai workflow artifact.

## Status tahap awal
- [x] Fondasi Flutter dan tema aplikasi
- [x] Supabase Auth: daftar dan masuk dengan email
- [x] Dashboard awal
- [x] Membaca lembaga milik pengguna/keanggotaan aktif
- [ ] Form pembuatan lembaga dan onboarding
- [ ] CRUD Data Induk
- [ ] CRUD Akademik
- [ ] Presensi
- [ ] Pengujian perangkat dan rilis APK

## Catatan
Aplikasi ini masih tahap pengembangan. Jangan gunakan untuk menyimpan data operasional sekolah sebelum seluruh alur, validasi, otorisasi peran, dan pengujian selesai.
