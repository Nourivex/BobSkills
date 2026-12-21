# Template `brief.md` (ringkas, bertahap)

Tulis brief yang cukup jelas untuk builder, tanpa menulis resep geometri. **Jangan mengukur piksel referensi atau membaca sumber Bob** — itu tugas builder.

```md
# Brief — <Nama Model>

- Slug: `<slug>`
- Dibuat: <YYYY-MM-DD>
- Referensi: `reference/<file>` atau "tidak ada"
- Format output: GLB / STL / OBJ + render PNG <ukuran, mis. 1024x1024>
- Build mode: `staged-gated` (berhenti tiap versi minta persetujuan user) / `staged-auto` (lanjut otomatis)

## 1. Permintaan user

<1–3 kalimat; kutip poin penting dari user.>

## 2. Asumsi (hal yang tidak disebut user)

- Dimensi riil: <P × L × T> meter, sumbu Z ke atas.
- Pose/varian: <mis. statis, tutup/terbuka>.
- Format & render: <mis. GLB + PNG 1024x1024, sudut pandang/framing, latar>.
- <asumsi lain yang relevan, mis. bagian yang boleh disederhanakan>

## 3. Fitur wajib (urut prioritas)

1. <bentuk/komponen utama + material/warna>
2. <komponen pendukung penting>
3. <detail kunci yang paling terlihat di referensi>
...

## 4. Rencana tahapan (build bertahap — satu tahap per panggilan builder)

- **v1 — <fokus, mis. Blockout & siluet>:** <apa yang harus sudah ada; apa yang belum perlu di tahap ini>
- **v2 — <fokus, mis. Komponen utama>:** <tambahan/perbaikan dari v1>
- **v3 — <fokus, mis. Detail & material>:** <tambahan/perbaikan dari v2>
- **v4 — Final:** <material akhir, pencahayaan, scene, kamera, render final, ekspor out/, cek bersih>

Aturan: tiap tahap harus berakhir dengan skrip valid (semua part watertight, tanpa warnings) dan snapshot `versions/vN/` (`<slug>.pipe`, `render.png`, `checks.json`). Objek sederhana cukup 2–3 tahap; objek kompleks 3–5 tahap. Jangan menggabungkan semua detail ke v1.

## 5. Render & output

- File final: `out/<slug>.glb|stl|obj`, `out/<slug>.png`, `out/checks.json`
- Render: <ukuran, sudut pandang, framing, latar, pencahayaan/citra>
- <hal yang tidak boleh muncul, mis. lantai/horizon>

## 6. Kriteria sukses (Definition of Done)

- [ ] <ciri utama langsung dikenali sesuai referensi/brief>
- [ ] <proporsi/ukuran sesuai asumsi>
- [ ] <material/warna utama benar>
- [ ] Semua tahap v1…vN punya snapshot `versions/vN/`; `out/` final cocok dengan tahap final
- [ ] Semua part `watertight: true`, tanpa `warnings`; `manifest.json` `built`
```

## Catatan

- Jika referensi gambar ada, sebut file-nya dan poin visual yang penting (bentuk, warna, pose) — bukan koordinat hasil pengukuran piksel.
- Jika referensi tidak ada, brief tetap harus memuat dimensi & fitur yang bisa dinilai reviewer.
- Tahapan adalah **milestone visual** (progresif), bukan nomor revisi. Perbaikan dalam tahap yang sama menimpa snapshot `vN` yang sama; jika tahap sudah approved dan user minta perubahan besar, jadikan tahap/versi berikutnya.
- Detail implementasi (bentuk primitif, koordinat, material Bob, kekuatan lampu) diserahkan ke `model-builder`; reviewer menilai terhadap brief ini.
