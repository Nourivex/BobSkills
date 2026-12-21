# Membaca cek & memperbaiki masalah umum

## Output `bob eval --json`

Satu baris JSON. Contoh:

```json
{"ok":true,"elapsed_ms":353,"parts":{"plate":{"faces":220,"watertight":true,"genus":1,
"volume":2.854,"bbox_min":[-2,-1,-0.2],"bbox_max":[2,1,0.2],"material":"steel"}},
"lights":1,"written":["plate.glb","plate.png"],"render":"render 640x360 spp=16 ..."}
```

| Field | Arti |
|---|---|
| `ok` | `true` jika tidak ada error fatal |
| `parts.<nama>.watertight` | `true` = solid tertutup rapat tanpa tepi terbuka |
| `parts.<nama>.components` | jumlah potongan terpisah; muncul jika > 1 |
| `parts.<nama>.genus` | jumlah "lubang" tembus (mug dengan handle = 1); muncul jika > 0 |
| `parts.<nama>.faces` | jumlah segitiga/face |
| `parts.<nama>.volume` | volume m³ |
| `parts.<nama>.bbox_min/max` | kotak pembatas `[x,y,z]` — pakai untuk cek ukuran & posisi |
| `parts.<nama>.material` | material part |
| `warnings` | daftar peringatan (bisa juga per part / di baris terpisah) |
| `written` | file yang ditulis (`--out`/`--render`) |

Error bahasa/skrip: pesan berisi **baris, kolom, dan penyebab**. Perbaiki tepat di titik itu lalu jalankan ulang.

## Tabel gejala → perbaikan

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| `watertight: false` | cutter tidak menembus penuh, part terbuka (`shell(open_top=true)`), solid hanya bersentuhan di tepi | perbesar cutter agar melewati solid di semua sisi; tutup / `solidify`; buat overlap sebelum `add` |
| `components > 1` | ada potongan mengapung / tidak tersambung | pindahkan atau sambung dengan `add`/`join`, atau pisahkan jadi part sendiri jika memang disengaja |
| warning "parts X and Y almost touch (gap …)" | dua part hampir menempel | gabung dengan `add()` atau geser menjauhi |
| warning cut misses / cut tidak mengenai | cutter di luar atau meleset | cek koordinat `at=` dan ukuran cutter terhadap bbox target |
| warning "add drops material" | `add()` memakai material part utama, material tool hilang | satu material per part; jadikan part terpisah jika warnanya beda |
| `mat` tak dikenal / warning material | nama preset salah | gunakan preset valid (`steel`, `walnut`, …) atau `color=(r,g,b)` / `color="#rrggbb"` |
| bentuk bulat tampak facet / garis-garis setelah `add`/`cut` | normal tidak dihaluskan ulang | tambahkan `\| smooth()` di akhir rantai |
| part terlalu kecil/besar / posisi salah | satuan atau origin | angka dalam meter; bentuk berpusat di origin → pakai `z0=` / `align()` / `at=` |
| error `--strict` pada `extrude2d`/`revolve` | outline self-crossing | perbaiki urutan titik; atau sementara `--no-strict` (tidak disarankan) |
| `--out` hanya berisi part terakhir | default hanya menyimpan hasil akhir | pakai `--scene` untuk semua part + lampu + kamera |
| error `No such file or directory` | path salah / beda folder | pastikan workdir = folder model dan path relatif ada |
| `Docker engine is not running` | Docker Desktop belum dinyalakan | nyalakan Docker Desktop, tunggu *Engine running* |

## Tips iterasi

- Cek cepat (tanpa render): `..\..\.bob\bob.cmd eval --json <slug>.pipe` — milidetik.
- Render murah: `--preview --render out/preview.png` (~400 px, 8 spp).
- Bandingkan `bbox_min/max` dengan brief — ukuran dalam meter, Z ke atas.
- Pakai `/` pada argumen path Bob (`out/preview.png`), bukan `\` — backslash akan menjadi nama file literal di dalam container.
- Untuk scene dengan banyak part, beri nama deskriptif; nama muncul di JSON dan GLB.
- Variabel level atas (`w = 1.2`) memudahkan sweep: `--variant w=0.8`.
