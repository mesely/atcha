# Atcha HS ölçüm

North Star: **W3C** — son 7 günde en az 3 ayrı günde iki partnerin de ortak bir öğeyi açtığı (joint reveal) çift sayısı.
Aktivasyon: `first_joint_reveal` (kayıt değil). Kaynak: `docs/research/deep-research-2026-10` rapor 1 ve 6.

- Olaylar: `public.analytics_events` (kapalı isim listesi, içerik taşımayan özellik beyaz listesi;
  `20261009000600_measurement.sql`). Sunucu `pair_completed`, `joint_reveal`, `first_joint_reveal` yazar.
- Pano görünümleri `analytics` şemasında (REST'e kapalı): `funnel`, `w3c_weekly`, `pair_retention`,
  `push_funnel`, `paywall_funnel`, `couple_daily_facts`.
- Haftalık rapor: `supabase db query --linked -o json -f tool/analytics/weekly_report.sql`
- Deneyler: `experiment_arm(p_experiment, p_arms)` çift başına sabit kol döndürür. İlk yüzlerce aktive çift
  oluşmadan A/B sonucu yorumlanmaz (rapor 6: ~170 çift/kol).
- Cevap/mesaj/anı metni, fotoğraf ya da isim hiçbir analitik alana yazılmaz (KVKK özel nitelikli veri riski).
