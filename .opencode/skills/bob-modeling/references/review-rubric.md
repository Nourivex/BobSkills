# Rubrik review & template REVIEW.md

Dipakai oleh **model-reviewer**. Review bersifat read-only: reviewer hanya menulis `models/<slug>/REVIEW.md`.
Sumber bukti: `brief.md`, `reference/*`, `<slug>.pipe`, `out/checks.json`, `out/<slug>.png`, dan output `eval --json` yang dijalankan ulang bila perlu.

## Prinsip

- Nilai terhadap **brief** dan **referensi**. Jika referensi gambar ada di `reference/`, bandingkan bentuk, proporsi, fitur, material/warna, dan pose/susunan. Jika tidak ada, nyatakan eksplisit "tanpa referensi — dinilai terhadap brief".
- Jangan mengarang. Setiap temuan harus merujuk file/bagian konkret (mis. "kaki (baris 2) silinder 6 segmen" atau "out/checks.json: warnings kosong").
- Pisahkan temuan **blocking** (harus diperbaiki sebelum PASS) dan **minor** (saran, tidak menghalangi).

## Kriteria & bobot

| # | Kriteria | Blocking jika… | Skor 1–5 |
|---|---|---|---|
| A | Integritas geometri (`watertight`, `components`, `genus`, tanpa `warnings`) | ada part tidak watertight, warning, atau komponen tak sesuai rencana | |
| B | Kesesuaian ukuran/bentuk dengan brief (bbox, proporsi, fitur wajib) | dimensi/fitur kunci menyimpang jelas | |
| C | Kesesuaian material/warna dengan brief & referensi | material/warna utama salah | |
| D | Kemiripan terhadap referensi (jika ada): bentuk, detail, proporsi, pose | perbedaan besar yang langsung terlihat | |
| E | Kelengkapan & kualitas output (`<slug>.pipe`, `out/*`, render jelas dan sesuai sudut/framing brief, `manifest.json` konsisten, **build bertahap**: `versions/vN/` lengkap & cocok dengan `out/` final) | file output hilang, render terpotong/kosong, skrip tidak sama dengan output, atau snapshot tahap model bertahap hilang/tidak cocok | |

Skor: 5 = sangat baik, 4 = sesuai, 3 = cukup (ada minor), 2 = kurang, 1 = salah/tidak ada.

## Verdict

- **`PASS`** = tidak ada temuan blocking **dan** rata-rata skor ≥ 4.0.
- **`NEEDS REVISION`** = ada minimal satu temuan blocking atau rata-rata < 4.0.

## Template `REVIEW.md`

```md
# Review — <Nama Model>

- Slug: `<slug>`
- Putaran: <N>
- Tanggal: <YYYY-MM-DD>
- Reviewer: model-reviewer
- Referensi: <daftar file di reference/ | "tidak ada — dinilai terhadap brief">

## Verdict: PASS | NEEDS REVISION

<Ringkasan 2–4 kalimat.>

## Tabel penilaian

| Kriteria | Skor | Catatan |
|---|---|---|
| A. Integritas geometri | n/5 | … |
| B. Ukuran & bentuk vs brief | n/5 | … |
| C. Material & warna | n/5 | … |
| D. Kemiripan referensi | n/5 / n.a. | … |
| E. Kelengkapan & kualitas output | n/5 | … |
| **Rata-rata** | **n.n** | |

## Temuan blocking

1. …
   - Bukti: …
   - Perbaikan disarankan: …

## Temuan minor

1. …

## Kepatuhan build bertahap

- Rencana tahapan di brief: `v1 … vN`
- Snapshot `versions/`: <daftar yang ada; lengkap/tidak>
- Konsistensi dengan `out/` final: <cocok/tidak; model pra-bertahap = tidak berlaku>

## Perbandingan terhadap referensi (jika ada)

- Bentuk/proporsi: …
- Detail/fitur: …
- Material/warna: …
- Pose/susunan: …

## Riwayat putaran

- Putaran 1 (tanggal): NEEDS REVISION — …
```

Jika tidak ada temuan pada suatu bagian, tulis "Tidak ada".
