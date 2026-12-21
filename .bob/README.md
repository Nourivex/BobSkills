# Bob — pemasangan portable (Docker)

Bob adalah program Linux 64-bit yang statis. Di mesin ini ia dijalankan lewat Docker,
dengan image `bob:local` yang hanya berisi satu file binary (~1,2 MB).

| File | Fungsi |
|---|---|
| `bob` | binary Bob (salinan `bob/dist/bob-linux-x86_64`, SHA-256 terverifikasi) |
| `Dockerfile` | image `scratch` + binary, tanpa OS di dalamnya |
| `bob.cmd` | launcher Windows (cmd/PowerShell): mount folder aktif ke `/work` |
| `bob.sh` | launcher untuk Git Bash / MSYS |
| `setup.ps1` | build image, cek checksum, dan uji `bob version` |
| `after-reboot.ps1` | persiapan otomatis setelah restart Windows (WSL → Docker → Bob) |
| `selftest/` | contoh `plate.pipe` + hasil uji `plate.glb`, `plate.png` (boleh dihapus) |

## Pakai

```powershell
.\.bob\bob.cmd version          # cek pemasangan
.\.bob\bob.cmd spec             # pelajari bahasa Bob (~1000 token)
.\.bob\bob.cmd eval --json --out plate.glb --render plate.png plate.pipe
```

Contoh `plate.pipe`:

```
plate = box(4.0, 2.0, 0.4)
  | bevel(vertical, 0.3, segs=6)
  | cut(cyl(0.5, 0.6, segs=64))
  | mat("steel", metallic=1, roughness=0.3)
light("area", at=(-3,-4,5), look=(0,0,0), power=900, size=3)
camera((4.2,-5.0,3.4), (0,0,0), fov=34)
render(size=(1280,720), spp=64)
```

## Catatan

- Folder tempat perintah dijalankan otomatis menjadi `/work` di dalam container, jadi
  path relatif (`plate.pipe`, `--out out/x.glb`) bekerja normal.
- Path absolut Windows (`C:\...`) tidak dikenali di dalam container; pakai path relatif.
- File hasil (GLB/STL/OBJ/PNG/GIF) ditulis ke folder kerja Anda.
- Docker Desktop harus berjalan. Kalau image hilang, jalankan `.\.bob\setup.ps1`.
- Sumber lengkap, contoh, dan skill agent ada di `bob/` (mis. `bob\skills\bob\SKILL.md`,
  `bob\examples\`).
