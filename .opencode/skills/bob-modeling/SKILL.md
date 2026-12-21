---
name: Bob Modeling Pipeline
description: Alur kerja pemodelan 3D bertahap dengan Bob di workspace ini — satu tahap vN per panggilan, menulis skrip .pipe secara inkremental, cek/eval, snapshot versions/vN, ekspor GLB/STL/OBJ + PNG di tahap final, manifest, dan review terhadap brief/referensi.
---

# Bob Modeling Pipeline

> **Khusus subagent `model-builder` dan `model-reviewer`.** Agent utama (Manager) **tidak boleh** menjalankan langkah di skill ini. Jika kamu Manager: muat skill `model-manager`, lalu delegasikan pekerjaan lewat tool `subagent` (`agent: "model-builder"` / `"model-reviewer"`).

Gunakan skill ini saat bertindak sebagai subagent untuk membuat, mengubah, atau menilai model di `models/<slug>/`.
Referensi pendukung (baca sesuai kebutuhan, path relatif terhadap folder skill ini):

- `references/bob-language.md` — cheat sheet bahasa Bob (bentuk, operasi, material, lampu, kamera, render)
- `references/checks-and-fixes.md` — cara membaca output cek dan memperbaiki masalah umum
- `references/review-rubric.md` — rubrik penilaian & template `REVIEW.md` untuk reviewer

Sumber lengkap: `bob/skills/bob/SKILL.md`, `bob/examples/*.pipe`, dan `..\..\.bob\bob.cmd spec` (atau `spec all`).

## 0. Konteks workspace

- Satu objek = satu folder `models/<slug>/` (slug kebab-case ASCII, mis. `jam-dinding-wellington`).
- Jalankan semua perintah Bob dengan workdir = **folder model**, memakai path relatif:

```powershell
..\..\.bob\bob.cmd spec                      # ringkasan bahasa
..\..\.bob\bob.cmd eval --json <slug>.pipe
..\..\.bob\bob.cmd eval --preview --render versions/v1/render.png <slug>.pipe
..\..\.bob\bob.cmd eval --scene --out out/<slug>.glb --render out/<slug>.png <slug>.pipe
```

- Docker Desktop harus berjalan; `bob.cmd` memberi pesan jelas jika engine mati.
- Path argumen Bob selalu relatif dan **pakai `/`** (mis. `versions/v1/render.png`), jangan `\`.
- Jangan pernah mengubah `bob/` (repo sumber) atau `.bob/` (instalasi).

## 0b. Mode bertahap (WAJIB) — satu panggilan = satu tahap

Model baru dibangun sebagai milestone `v1 → v2 → … → vN` sesuai **Rencana tahapan** di `brief.md`.

- **Kerjakan HANYA tahap `vN` yang diminta Manager.** Jangan lanjut ke tahap berikutnya dan jangan mengekspor `out/` final kecuali diminta untuk tahap final.
- Mulai dari `models/<slug>/<slug>.pipe` yang sudah ada (hasil tahap sebelumnya) dan **tambahkan/perbaiki secara inkremental**; jangan menulis ulang seluruh skrip dari nol kecuali file belum ada.
- **Setiap tahap harus selesai dalam keadaan bersih:** `eval --json` → `ok: true`, semua part `watertight: true`, `components`/`genus` sesuai rencana, **tidak ada `warnings`**, dimensi sesuai brief. Jangan tinggalkan skrip setengah jalan.
- **Snapshot tiap tahap** di `versions/vN/`:
  - `versions/vN/<slug>.pipe` — salinan skrip tahap itu
  - `versions/vN/render.png` — render visual tahap itu (lihat dengan tool `read` untuk menilai sendiri sebelum lapor)
  - `versions/vN/checks.json` — output `eval --json` tahap itu
- **Manifest:** builder menambah/mengganti entri `versions` untuk `vN` dengan `status: "in-progress"`, mengisi `stage: "vN"`, dan `status` global `"building"` (tahap antara) atau `"built"` (tahap final). Jangan mengubah `build_mode`, `review`, atau menandai `"approved"` — itu milik Manager. Update `updated` dan metrik ringkas `checks`.
- **Revisi tahap yang sama** (diminta Manager / temuan review): timpa file di `versions/vN/`, kembalikan status entri ke `"in-progress"`, jangan menaikkan nomor tahap. Jangan menyentuh folder `versions/vX/` tahap lain.

Contoh entri manifest:

```json
{
  "version": "v1",
  "title": "Blockout & siluet",
  "status": "in-progress",
  "script": "versions/v1/<slug>.pipe",
  "render": "versions/v1/render.png",
  "checks": "versions/v1/checks.json",
  "date": "YYYY-MM-DD"
}
```

## 1. Tulis skrip

- File kerja: `models/<slug>/<slug>.pipe`. Baca `brief.md` (termasuk Rencana tahapan), `reference/`, dan `manifest.json` lebih dulu.
- Angka dalam meter, Z ke atas, sudut derajat. Bentuk berpusat di origin — pakai `z0=` agar berdiri di lantai.
- Beri nama tiap part (`meja = ...`, `kaki = ...`); nama menjadi nama node di GLB.
- Satu material per part (`mat(...)` di akhir rantai). Bagian berwarna berbeda = part terpisah.
- Variabel & helper (`def f(x) = ...`) di level atas agar mudah diubah lewat `--variant`/`--set`.
- Bangun bertahap: di `v1` utamakan proporsi & siluet; komponen/detail/material ditambah di tahap berikutnya sesuai brief.

## 2. Loop cek (wajib sampai bersih)

```powershell
..\..\.bob\bob.cmd eval --json <slug>.pipe
```

Baca JSON: `parts.<nama>.watertight`, `components`, `genus`, `volume`, `bbox_min/max`, `faces`, `material`, dan daftar `warnings`.
Perbaiki sampai: semua `watertight: true`, `components` sesuai rencana, tidak ada `warnings`, ukuran sesuai brief.
Simpan output eval terakhir ke `versions/vN/checks.json` (mis. `... | Out-File -Encoding utf8 versions/vN/checks.json`).
Detail arti dan perbaikan: `references/checks-and-fixes.md`.

## 3. Snapshot visual tiap tahap

```powershell
# tahap antara: cepat
..\..\.bob\bob.cmd eval --preview --render versions/vN/render.png <slug>.pipe
# bila detail halus perlu dinilai lebih jelas, render kualitas lebih tinggi ke path yang sama
..\..\.bob\bob.cmd eval --render versions/vN/render.png <slug>.pipe
```

Lihat `versions/vN/render.png` dengan tool `read` (gambar). Periksa siluet, proporsi, komponen tahap ini, material, framing, pencahayaan. Ulangi skrip → cek → render sampai layak. Lalu salin skrip: `Copy-Item <slug>.pipe versions/vN/<slug>.pipe -Force`, dan perbarui `manifest.json`.

## 4. Tahap final: ekspor & manifest

Hanya di **tahap final** (diminta Manager) ekspor output akhir:

```powershell
# default GLB + PNG
..\..\.bob\bob.cmd eval --scene --out out/<slug>.glb --render out/<slug>.png <slug>.pipe
# STL / OBJ: ganti ekstensi --out; sesuaikan --scene bila perlu
..\..\.bob\bob.cmd eval --out out/<slug>.stl --render out/<slug>.png <slug>.pipe
```

- `--scene` wajib bila model banyak part + lampu + kamera (agar semua masuk GLB).
- Simpan JSON eval final ke `out/checks.json`, salin skrip ke `versions/vN/<slug>.pipe`, salin render final ke `versions/vN/render.png`, salin checks ke `versions/vN/checks.json`.
- Perbarui `manifest.json`: `status: "built"`, `stage: "vN"`, entri `versions` tahap final (status `"in-progress"`), metrik, daftar `outputs`, `updated`. Jangan menimpa `brief.md` atau `REVIEW.md` (milik Manager/reviewer).

## 5. Review terhadap brief & referensi (untuk model-reviewer)

Reviewer membandingkan hasil dengan `brief.md`, `reference/*`, `out/<slug>.png`, `out/checks.json`, dan skrip. Ikuti `references/review-rubric.md`; tulis `REVIEW.md` dengan `Verdict: PASS` atau `Verdict: NEEDS REVISION` + temuan blocking/minor + saran perbaikan konkret. Untuk model bertahap, verifikasi juga bahwa tiap tahap di brief punya `versions/vN/` dan `out/` final cocok dengan snapshot tahap final.

## Variasi & batch

- Banyak model sekaligus: `--out-dir out a.pipe b.pipe` (folder harus ada), `--ext stl` untuk format lain.
- Sweep parameter: `--variant w=0.8 --variant "w=1.6;top=\"steel\"" file.pipe`.
- Ganti nilai variabel level atas sekali jalan: `--set w=2`.
- Animasi: `render(frames=48, fps=24)` + `t`/`frame` di skrip; `--render clip.gif` untuk GIF, `.y4m` untuk video.
- Cek cepat tanpa render: `--preview` (400 px, 8 spp, di bawah 1 dtk).

## Checklist sebelum lapor

- [ ] Hanya tahap `vN` yang diminta yang dikerjakan; tidak lanjut sendiri.
- [ ] Skrip bersih: semua part watertight, tanpa warnings; ukuran/material sesuai tahap.
- [ ] Snapshot `versions/vN/`: `<slug>.pipe`, `render.png`, `checks.json` lengkap dan sinkron.
- [ ] `manifest.json` diperbarui (`building`/`built`, `stage`, `versions` entri `in-progress`, metrik, `updated`); `review` tidak disentuh.
- [ ] Tahap final: `out/<slug>.glb|stl|obj`, `out/<slug>.png`, `out/checks.json` ada dan cocok dengan snapshot final.
- [ ] Laporan menyebut apa yang sudah terlihat, metrik, file, dan sisa untuk tahap berikutnya.
