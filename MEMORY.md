# MEMORY.md — Memori Proyek

> Dokumen hidup. Hanya **Manager** yang memperbarui. Tambahkan fakta yang terbukti, keputusan, pelajaran, dan riwayat model. Jangan menghapus riwayat; tandai usang jika berubah.

## 1. Identitas

- Workspace: `C:\Users\LABKOM\Documents\Models`
- Tujuan: produksi model 3D terstruktur — satu folder per objek berisi skrip, cek, output, dan hasil review.
- Bahasa kerja dengan user: Indonesia. Istilah teknis apa adanya.

## 2. Lingkungan (terverifikasi 2026-12-21)

- Windows 11 Home Single Language build 26300, AMD64, 12 core, RAM ~16 GB, disk bebas ~159 GB.
- Bob **1.0.1** — binary statis Linux x86-64 (`bob/dist/bob-linux-x86_64`, SHA-256 `0fa36bc59cf6885620d5522a4987cd3e95e4d81547514da7076b2edf15b36123`, cocok dengan `SHA256SUMS`).
- Dipasang portable di `.bob/` lewat Docker image `bob:local` (`FROM scratch` + binary, ~1,2 MB). Launcher: `.bob\bob.cmd` (fallback PATH ke `C:\Program Files\Docker\Docker\resources\bin`; cek engine hidup dan image ada).
- Docker Desktop 4.103.0 + WSL2. Fitur `VirtualMachinePlatform` & `Microsoft-Windows-Subsystem-Linux` aktif (dipasang manual via DISM, sudah restart).
- Docker Desktop **tidak autostart**; harus dinyalakan dulu sebelum memakai Bob.
- Perintah Bob dari folder model: `..\..\.bob\bob.cmd <args>` dengan path relatif (Docker mount folder aktif ke `/work`).
- Repo sumber Bob: `bob/` (read-only) — `examples/`, `skills/bob/SKILL.md`, `docs/`, `bench/`.
- Skill: `.opencode/skills/model-manager/` (untuk Manager — alur brief, delegasi `subagent`, verdict) dan `.opencode/skills/bob-modeling/` (untuk subagent builder/reviewer — teknis Bob). Subagent: `.opencode/agents/model-builder.md`, `model-reviewer.md`.
- Uji awal: `plate.pipe` 353 ms (640×360, spp 16); meja walnut 1280×720 spp 128 ≈ 11,4 dtk, 12 thread.

## 3. Konvensi

- Satu objek = `models/<slug>/` (kebab-case ASCII).
- Isi minimal: `brief.md`, `<slug>.pipe` (skrip kerja terbaru), `versions/v1…vN/` (`<slug>.pipe`, `render.png`, `checks.json`), `manifest.json`, `REVIEW.md`, `out/` (`<slug>.glb|stl|obj`, `<slug>.png`, `checks.json`, opsional `preview.png`).
- **Build bertahap wajib** untuk model baru: `brief.md` memuat Rencana tahapan `v1…vN` + `build_mode` (`staged-gated` default: berhenti tiap tahap minta persetujuan user; `staged-auto`: lanjut otomatis). Satu panggilan `model-builder` = satu tahap. Snapshot tiap tahap di `versions/vN/`; `out/` final hanya diekspor di tahap final.
- `manifest.json` menyimpan `build_mode`, `stage` (tahap aktif/terakhir), `versions[]` (`version`, `title`, `status` `in-progress`→`approved`, `script`, `render`, `checks`, `date`).
- Manager menilai `versions/vN/render.png` + `checks.json` tiap tahap; belum layak dikembalikan ke builder (maks 3 percobaan per tahap).
- Referensi user di `reference/`; dirujuk di `brief.md` + `manifest.json`.
- Status model: `draft` → `building` → `built` → (`needs-revision` → `built` …) → `pass` → `delivered`.
- Verdict reviewer: `PASS` atau `NEEDS REVISION`. Maksimal 3 putaran review.
- Manajer = agent utama; builder & reviewer = subagent (lihat `AGENTS.md`). Model lama `meja-walnut` dibuat pra-bertahap (tanpa `versions/`, tidak diubah).

## 4. Keputusan

- 2026-12-21: Bob dijalankan via Docker Desktop (pilihan user) memakai binary lokal `dist/`, bukan unduh ulang dari GitHub.
- 2026-12-21: Folder per objek ditempatkan di bawah `models/` agar root workspace bersih.
- 2026-12-21: Pipeline Manager → model-builder → model-reviewer dengan verdict wajib sebelum dianggap selesai.
- 2026-12-21: Catatan minor review `meja-walnut` (nada walnut pucat karena area light 600 W yang tertulis eksplisit di brief) TIDAK diubah otomatis; jadi opsi untuk user, bukan revisi paksa.
- 2026-12-21: Skill dipisah per peran — `model-manager` untuk agent utama (hanya brief ringkas, delegasi `subagent`, verdict, manifest/MEMORY) dan `bob-modeling` untuk subagent (teknis Bob). Manager dilarang menulis `.pipe`, menjalankan Bob, atau membaca `bob/src`.
- 2026-12-21: Jika user menduga subagent tidak bisa dipakai, Manager wajib mencoba memanggil `subagent` lebih dulu; jika error, laporkan pesannya — jangan mengambil alih pekerjaan builder/reviewer.
- 2026-12-21: Build bertahap wajib (`v1…vN`), bukan sekali jadi — mengurangi risiko skrip raksasa gagal/buruk. Tiap tahap punya snapshot `versions/vN/` dan dinilai Manager sebelum lanjut; default `staged-gated` berhenti tiap tahap untuk persetujuan user.

## 5. Riwayat model

| Slug | Nama | Dibuat | Status | Verdict | Catatan |
|---|---|---|---|---|---|
| `meja-walnut` | Meja walnut (contoh) | 2026-12-21 | delivered | PASS (4.75) | Pra-bertahap (tanpa `versions/`); uji penuh pipeline builder → reviewer, 1 putaran tanpa blocking; minor: nada walnut pucat (light 600 W dari brief) |
| `jam-dinding-wellington` | Jam dinding regulator "Wellington" | 2026-12-21 | draft | — | Brief + manifest draft; Rencana tahapan v1–v4 (blockout → dial & kaca → pendulum → final) siap; `build_mode: staged-gated`; belum ada `.pipe`/output |

## 6. Pelajaran

- Bentuk bulat (silinder) bisa tampak facet setelah `add`/`cut`; tambahkan `| smooth()` di akhir rantai operasi.
- `--out` hanya menyimpan part terakhir; pakai `--scene` untuk menyimpan semua part + lampu + kamera.
- Path di argumen harus relatif terhadap folder kerja; path absolut Windows tidak dikenal di dalam container.
- Argumen path Bob wajib pakai `/` (`out/meja-walnut.glb`); backslash `\` membuat file dengan nama literal aneh di dalam container.
- Iterasi cepat pakai `--preview --render out/preview.png` (sekitar 400 px, 8 spp).
- Sesi baru 2026-12-21 ("Model 3D mendekati referensi") macet: agent utama memuat skill modeling, mengukur piksel gambar & membaca `bob/src/*.rt` ±7 menit tanpa balasan teks, dan tidak pernah memanggil tool `subagent` (padahal tersedia). Perbaikan: skill `model-manager` dipisah + aturan keras di `AGENTS.md` + template brief ringkas.
- Jangan biarkan sesi tanpa balasan teks lebih dari 1–2 menit; tulis 1 kalimat status ke user sebelum memanggil subagent, lalu akhiri giliran.
- 2026-12-21: Uji sesi baru setelah perbaikan (`ses_d692c1d8…`, diarsipkan) — agent utama langsung menulis status, memanggil `subagent` `model-reviewer` (read-only), lalu melaporkan `PASS 4.75`; tidak ada file berubah. Skill `model-manager` terdaftar otomatis.
- Model kompleks jangan dibuat sekali jadi; pecah jadi milestone visual (mis. v1 blockout/siluet → v2 komponen utama → v3 detail → v4 material/render final). Tiap tahap wajib dicek bersih dan dirender ke `versions/vN/` sebelum lanjut.
- Revisi dalam tahap yang sama menimpa `versions/vN/` (tidak menaikkan nomor tahap); kenaikan versi hanya untuk tahap baru.
- 2026-12-21: Uji kering sesi baru untuk alur bertahap (diarsipkan) — Manager membaca `MEMORY.md`, brief, manifest; mengenali tahap pertama `v1 — Blockout & siluet`, snapshot `versions/v1/`, gate user, dan reviewer baru dipanggil setelah tahap final; tidak ada file diubah.

## 7. Ide berikutnya

- `jam-dinding-wellington`: mulai dari tahap v1 (blockout & siluet), berhenti tiap tahap untuk persetujuan user; rencana v1–v4 ada di brief.
- Opsional `meja-walnut`: pekatkan nada walnut (turunkan power area light ke ~200–300 W atau `mat("walnut", scale=5, roughness=0.4)`) bila user mau mengubah ketentuan brief.
