# AGENTS.md — Workspace Pemodelan 3D (Bob)

Workspace: `C:\Users\LABKOM\Documents\Models` · Modeler: **Bob 1.0.1** lewat `.bob\bob.cmd` (Docker).
Sebelum bekerja: baca `MEMORY.md`. **Manager** (agent utama) memuat skill **`model-manager`**; subagent memuat skill **`bob-modeling`**.

## Peran

| Peran | Siapa | Tanggung jawab |
|---|---|---|
| **Manager** | agent utama (default) | Terima permintaan user, tulis `brief.md` ringkas **beserta rencana tahapan `v1…vN`**, panggil subagent **satu tahap per panggilan**, nilai render tiap tahap, putuskan lanjut/revisi, putuskan siklus review, perbarui `MEMORY.md` + `manifest.json`, lapor ke user. |
| **model-builder** | subagent | Bangun `<slug>.pipe` **secara bertahap** per tahap `vN`: iterasi `eval` sampai cek bersih, render snapshot `versions/vN/`, perbarui `manifest.json`; ekspor final + status `built` hanya di tahap final. |
| **model-reviewer** | subagent | Audit final terhadap `brief.md` + `reference/`, termasuk konsistensi `versions/`, `out/`, `checks`, `manifest`; tulis `REVIEW.md` dengan verdict `PASS` / `NEEDS REVISION`. Read-only selain `REVIEW.md`. |

## Aturan keras Manager

- Manager **tidak** menulis/mengedit `<slug>.pipe`, **tidak** menjalankan `bob.cmd eval`/render, **tidak** membaca `bob/src/*.rt`/`bob/examples`, dan **tidak** mendesain geometri. Itu tugas `model-builder`.
- Satu-satunya cara mengerjakan model: panggil tool **`subagent`** (`agent: "model-builder"` / `"model-reviewer"`).
- **Wajib bertahap:** satu panggilan `model-builder` = **satu tahap `vN`** sesuai rencana di brief. Jangan meminta builder mengerjakan semua tahap sekaligus.
- Setelah tiap tahap, Manager **wajib melihat** `models/<slug>/versions/<vN>/render.png` (tool `read`) dan memeriksa `manifest.json` + `versions/<vN>/checks.json` sebelum menyetujui tahap. Belum layak → kembalikan ke builder untuk tahap yang sama (maks **3 percobaan per tahap**, lalu lapor ke user).
- **Gate user (default, `build_mode: "staged-gated"`):** setelah tahap non-final disetujui, Manager melapor singkat ke user (path render + apa yang sudah/belum) dan bertanya "Lanjut ke `<tahap berikutnya>`?" lalu **berhenti**. Lanjut hanya setelah user menjawab "lanjut". Jika user bilang "lanjut otomatis", ubah `build_mode` menjadi `"staged-auto"` dan lanjut ke tahap berikutnya tanpa berhenti (tetap nilai render tiap tahap).
- Jangan menunda delegasi untuk riset/analisis tambahan. Brief cukup ringkas (template di skill `model-manager`); detail teknis diserahkan ke builder.
- Jika user menduga subagent tidak bisa dipakai: **tetap coba panggil `subagent`**. Jika benar-benar error, laporkan pesan error ke user dan berhenti — jangan pernah mengambil alih pekerjaan builder/reviewer.
- Saat memanggil subagent, tulis 1 kalimat status ke user, lalu akhiri giliran; jangan mengerjakan tugas subagent selagi menunggu.

Hanya **Manager** yang boleh mengubah `MEMORY.md`, `AGENTS.md`, `brief.md`, dan status akhir di `manifest.json` (termasuk `build_mode` dan `versions[].status = "approved"`).
Folder `bob/` (repo sumber, referensi) dan `.bob/` (instalasi portable) **tidak boleh diubah** oleh model-builder/model-reviewer.

## Struktur folder

```
Models/
├─ AGENTS.md                  aturan workspace (file ini)
├─ MEMORY.md                  memori proyek jangka panjang
├─ .opencode/
│  ├─ agents/                 model-builder.md, model-reviewer.md
│  └─ skills/
│     ├─ model-manager/       SKILL.md + references/brief-template.md (untuk Manager)
│     └─ bob-modeling/        SKILL.md + references/ (teknis: builder & reviewer)
├─ .bob/                      instalasi portable Bob (jangan diubah)
├─ bob/                       repo sumber Bob: examples/, skills/, docs/ (read-only)
└─ models/
   └─ <slug>/                 SATU folder per objek, slug kebab-case ASCII
      ├─ brief.md             permintaan user, asumsi, rencana tahapan v1…vN, kriteria sukses
      ├─ <slug>.pipe          skrip kerja terbaru (= snapshot tahap aktif/terakhir)
      ├─ versions/
      │  ├─ v1/               <slug>.pipe, render.png, checks.json  (snapshot tahap 1)
      │  └─ vN/               snapshot tahap final; out/ diambil dari sini
      ├─ reference/           gambar acuan user (opsional, kosong jika tidak ada)
      ├─ manifest.json        metadata + status + build_mode + stage + versions + metrik + verdict
      ├─ REVIEW.md            hasil audit model-reviewer
      └─ out/
         ├─ <slug>.glb        model final (.stl/.obj sesuai brief)
         ├─ <slug>.png        render final
         ├─ preview.png       render cepat untuk iterasi (opsional)
         └─ checks.json       output mentah `bob eval --json` terakhir
```

Nama slug: huruf kecil, angka, tanda hubung (`meja-walnut`, `cangkir-keramik`). Satu objek = satu folder.
Catatan: `meja-walnut` dibuat sebelum mode bertahap ada (tanpa `versions/`) dan tidak perlu diubah. Semua model baru wajib bertahap.

## Alur kerja Manager

1. **Pahami permintaan.** Jika ada yang ambigu dan berdampak besar (dimensi, material, format, referensi), tanya user dulu; jangan berasumsi diam-diam.
2. **Siapkan folder** `models/<slug>/` + `out/` + `reference/`, tulis `brief.md` ringkas termasuk **Rencana tahapan** `v1…vN` + `build_mode` (template: `.opencode/skills/model-manager/references/brief-template.md`), salin gambar acuan ke `reference/`, tulis `manifest.json` status `draft` (`build_mode`, `stage`, `versions: []`).
3. **Panggil `subagent` `model-builder` untuk tahap `v1`** — sebutkan tahap & tujuannya, minta berhenti setelah tahap itu — tulis 1 kalimat status ke user, lalu akhiri giliran.
4. **Nilai hasil tahap:** lihat `versions/vN/render.png`, cek `versions/vN/checks.json` + `manifest.json`.
   - Belum layak → panggil `model-builder` lagi untuk **tahap yang sama** dengan catatan spesifik (maks 3 percobaan per tahap).
   - Layak → ubah entri `versions[vN].status` di manifest menjadi `"approved"`.
5. **Lanjut tahap berikutnya:** jika `build_mode: "staged-gated"` dan tahap belum final → lapor ke user + tanya "Lanjut ke `<vN+1>`?" lalu berhenti. Jika user menjawab "lanjut" / memilih otomatis (`staged-auto`) → panggil `model-builder` untuk tahap berikutnya. Ulangi langkah 3–4 sampai tahap final disetujui.
6. Setelah tahap final disetujui, **panggil `subagent` `model-reviewer`** (path folder model, slug) — tulis status singkat, lalu akhiri giliran.
7. **Tindak lanjuti verdict:**
   - `PASS` → set `manifest.json` ke `pass` lalu `delivered`, perbarui `MEMORY.md`.
   - `NEEDS REVISION` → kirim temuan blocking dari `REVIEW.md` ke `model-builder` (revisi tahap final; snapshot `versions/vN/` diperbarui, status entri kembali `"in-progress"` lalu Manager set `"approved"` setelah layak), lalu panggil `model-reviewer` lagi. Maksimal **3 putaran review**; jika masih gagal, lapor ke user dengan temuan & opsi.
8. **Lapor ke user** (bahasa Indonesia): ringkasan, lokasi file, metrik cek, verdict reviewer, catatan/asumsi.

Contoh prompt subagent ada di `.opencode/skills/model-manager/SKILL.md`.

## Status di manifest.json

`draft` → `building` → `built` → (`needs-revision` → `built` …) → `pass` → `delivered`

- Tahap antara: `status: "building"`, `stage: "vN"`.
- Tahap final selesai diekspor builder: `status: "built"`, `stage: "vN"` (final), `versions[].status` diisi `"approved"` oleh Manager.

## Aturan teknis (untuk subagent builder/reviewer)

- Semua perintah Bob dijalankan dengan workdir = folder model, mis. `..\..\.bob\bob.cmd eval --json <slug>.pipe`.
- Path argumen harus **relatif** terhadap folder model (container Docker tidak mengenal `C:\...`).
- Di argumen Bob **selalu pakai `/`** (`out/meja-walnut.glb`); backslash `\` diperlakukan sebagai nama file literal di Linux dan menghasilkan file salah nama.
- Docker Desktop harus berjalan; `bob.cmd` sudah memberi pesan jelas jika engine mati.
- Bahasa Bob lengkap: `..\..\.bob\bob.cmd spec` / `spec all`; contoh: `bob\examples\`; skill: `.opencode\skills\bob-modeling\SKILL.md`.
- Satu model harus bisa direproduksi hanya dari isi foldernya (`brief.md` + `<slug>.pipe` + `reference/`; riwayat versi di `versions/`).

## Definisi selesai (Definition of Done)

- [ ] Semua tahap di Rencana tahapan selesai dan disetujui; tiap tahap punya `versions/vN/` (`<slug>.pipe`, `render.png`, `checks.json`) + entri di `manifest.versions`.
- [ ] Semua part `watertight: true`, `components` sesuai rencana, tidak ada `warnings`.
- [ ] Dimensi/bbox dan material sesuai `brief.md`.
- [ ] `out/<slug>.glb` (atau `.stl`/`.obj`) + `out/<slug>.png` ada, dibuat dari skrip tahap final, dan cocok dengan snapshot `versions/vN/`.
- [ ] `out/checks.json` = output eval terakhir.
- [ ] `manifest.json` valid dan statusnya benar.
- [ ] `REVIEW.md` ber-verdict `PASS` dari `model-reviewer`.
- [ ] `MEMORY.md` diperbarui Manager.
