# BobSkills — Workspace Pemodelan 3D dengan Bob

Workspace [OpenCode](https://opencode.ai) untuk membuat model 3D secara terstruktur dengan **Bob 1.0.1** (dijalankan lewat Docker). Pekerjaan dibagi ke tiga peran: **Manager** mengatur alur, **model-builder** membangun model secara bertahap, dan **model-reviewer** mengaudit hasil akhir.

Repo ini menyimpan aturan, skill, agent, dan instalasi portable Bob — **bukan** hasil model. Folder `models/` sengaja di-ignore dan tetap lokal di tiap komputer.

## Fitur

- **Build bertahap** `v1 → v2 → … → vN`, dengan snapshot tiap tahap di `versions/vN/` (skrip, render, checks).
- **Gate persetujuan**: default berhenti tiap tahap (`staged-gated`), atau lanjut otomatis (`staged-auto`).
- **Review independen** oleh `model-reviewer` dengan verdict `PASS` / `NEEDS REVISION`.
- **Reproducible**: satu model cukup dari `brief.md` + `<slug>.pipe` + `reference/` + riwayat `versions/`.
- **Bob portable**: binary Linux di `.bob/` dijalankan lewat Docker, tanpa perlu instalasi Linux.

## Struktur repo

```
.
├─ AGENTS.md                     aturan workspace & alur Manager
├─ MEMORY.md                     memori proyek jangka panjang
├─ README.md
├─ .opencode/
│  ├─ agents/                    model-builder.md, model-reviewer.md
│  └─ skills/
│     ├─ model-manager/          SKILL.md + references/brief-template.md
│     └─ bob-modeling/           SKILL.md + references/ (bahasa Bob, cek, rubrik review)
├─ .bob/                         instalasi portable Bob (binary + launcher + setup)
├─ bob/                          submodule repo sumber Bob (read-only)
└─ models/                       LOKAL — tidak di-commit (ada di .gitignore)
   └─ <slug>/
      ├─ brief.md
      ├─ <slug>.pipe
      ├─ versions/v1…vN/         <slug>.pipe, render.png, checks.json
      ├─ reference/
      ├─ manifest.json
      ├─ REVIEW.md
      └─ out/                    GLB/STL/OBJ + PNG + checks.json
```

## Peran

| Peran | Siapa | Tugas |
|---|---|---|
| **Manager** | agent utama | tulis brief + rencana tahapan, delegasi satu tahap per panggilan, nilai render, gate user, update `manifest.json` & `MEMORY.md` |
| **model-builder** | subagent | bangun satu tahap `vN`, iterasi cek sampai bersih, snapshot `versions/vN/`, ekspor final di tahap akhir |
| **model-reviewer** | subagent | audit final terhadap brief & referensi, tulis `REVIEW.md` |

## Kebutuhan

- Windows 10/11 + PowerShell (atau Git Bash)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) — harus berjalan
- [OpenCode](https://opencode.ai)
- Git

## Instalasi

```powershell
git clone --recurse-submodules https://github.com/Nourivex/BobSkills.git
cd BobSkills
```

Jika lupa `--recurse-submodules`:

```powershell
git submodule update --init --recursive
```

Siapkan Bob (sekali per mesin, Docker Desktop harus hidup):

```powershell
.\.bob\setup.ps1        # build image bob:local + cek checksum + uji versi
.\.bob\bob.cmd version  # verifikasi pemasangan
```

> Opsional: `.\.bob\after-reboot.ps1` menyiapkan WSL/Docker/Bob setelah Windows restart.

## Cara pakai

1. Buka OpenCode di folder ini.
2. Minta model baru atau lanjutkan yang sudah ada, misalnya:
   > Buat model cangkir keramik dari referensi ini. Tinggi 10 cm.
3. Manager menulis `models/<slug>/brief.md` + rencana tahapan, lalu memanggil `model-builder` untuk **v1**.
4. Setelah tiap tahap Manager menilai render dan (default) bertanya: **"Lanjut ke v2?"**
   - Jawab `lanjut` untuk lanjut ke tahap berikutnya.
   - Jawab `lanjut otomatis` agar semua tahap + review berjalan tanpa berhenti.
5. Tahap final diekspor ke `models/<slug>/out/` (GLB/STL/OBJ + PNG), lalu diaudit `model-reviewer`.

Contoh prompt lanjutan:

> Lanjutkan model jam-dinding-wellington dari tahap terakhir.

## Status model (`manifest.json`)

`draft` → `building` → `built` → (`needs-revision` → `built` …) → `pass` → `delivered`

Build bertahap memakai `build_mode` (`staged-gated` / `staged-auto`), `stage`, dan `versions[]` (status `in-progress` → `approved`).

## Sinkronisasi workspace ke GitHub

`.env` berisi token GitHub dan **tidak ikut ter-commit** (template: `.env.example`). Isi `.env`:

```ini
GITHUB_TOKEN=...
GITHUB_USER=Nourivex
GITHUB_REPO=BobSkills
```

Set identitas lokal lalu commit/push:

```powershell
git config --local user.name "Nama Kamu"
git config --local user.email "email@kamu.com"
git add -A
git commit -m "Update workspace"
git push
```

Catatan:

- `models/` **tidak** ikut commit/push — hasil model tersimpan lokal dan bisa dicadangkan terpisah.
- Jangan commit `.env`; token sebaiknya disimpan lewat Git Credential Manager.

## Kredit

Bob: <https://github.com/Bndrwe/bob> — submodule `bob/` mengikuti lisensi repo aslinya.
