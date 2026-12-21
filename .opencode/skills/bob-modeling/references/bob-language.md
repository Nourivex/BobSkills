# Cheat sheet bahasa Bob

Bob-Pipe (kompatibel Sculta-Pipe): Z ke atas, meter, derajat, `#` komentar. Bentuk berpusat di origin.
Sumber resmi: `bob/skills/bob/SKILL.md`, `bob/examples/`, dan `..\..\.bob\bob.cmd spec [materials|scene|anim|sculta|cli|all]`.

## Dasar

```
name = shape(...) | op(...) | ...      # baris berlanjut dengan |
x = 0.5; def f(a, b=a*2) = expr        # variabel, fungsi
[e for i in range(n) if c]             # comprehension; list digabung dengan +
a if c else b                          # ternary
```

Math: `+ - * / // % **`, `sqrt sin cos tan asin acos atan atan2 exp log pow int float abs floor ceil round min max len sum range linspace zip str pi radians degrees`
Random: `rand(i, seed=0)` · `clamp(x, lo, hi)` · `spline(pts, n=8)` (kurva halus)

Argumen boleh posisional atau bernama. Semua bentuk menerima `at=(x,y,z)` atau `at=[titik,...]` (salinan di tiap titik), `z0=` (dasar di z0), `rot=(rx,ry,rz)`.

## Bentuk

| Bentuk | Keterangan |
|---|---|
| `box(sx, sy=sx, sz=sy)` | balok |
| `cyl(r, h, axis=z)` | silinder; `segs=32` default (mis. `segs=64` untuk halus) |
| `cone(r0, r1, h)` | kerucut / terpotong |
| `sphere(r)` / `icosphere(r, subdiv)` | bola |
| `torus(R, r)` | torus di bidang XY; `rings=` |
| `pipe(ro, ri, h)` | pipa berlubang |
| `polygon(n, r, h)` | prisma segi-n |
| `plane(sx, sy)` | bidang |
| `extrude2d([(x,y),...], z0, z1, holes=)` | profil 2D di-extrude |
| `revolve([(r,z),...], segs=32)` | putar profil (vas, gelas, pawn); titik terakhir = pertama berarti cincin |
| `tube([(x,y,z),...], r=0.08\|[r,...])` | tabung sepanjang lintasan 3D |
| `arc_tube(center, rx, rz=rx, start=-90, end=90, r=0.08)` | tabung melengkung |
| `sweep(profile2d, path3d)` | sapuan profil 2D sepanjang lintasan |
| `loft(...)` / `sheet(...)` / `terrain(...)` / `gear(...)` / `thread(...)` / `text3d(...)` | lihat `bob spec sculta` / `scene` |

## Operasi (chain dengan `|`)

| Operasi | Keterangan |
|---|---|
| `add(b, at=)`, `cut(b, at=)`, `intersect(b)` | boolean; atau `a+b`, `a-b`, `a*b` |
| `mirror(x\|y\|z)` | cermin |
| `array(n, step)` / `radial(n, r=, axis=)` | salinan berjajar / melingkar |
| `move(x,y,z)` · `rot(rx,ry,rz,origin=)` · `scale(s\|sx,sy,sz)` | transformasi |
| `align(x\|y\|z, min\|center\|max, val)` · `on(base)` · `align_z0(z)` | penempatan |
| `bevel(vertical\|horizontal\|top_rim\|bottom_rim\|outer_rim\|rim\|convex\|all, w, segs=1)` | bevel/chamfer (`segs=1` = chamfer) |
| `fillet(same, segs=4)` | pembulatan |
| `shell(t, open_top=true)` | cangkang/hollow |
| `solidify(t)` · `offset(t)` | penebalan / offset |
| `subsurf(levels)` · `smooth(angle=35)` · `flat()` | smoothing |
| `inst(...)` · `group("a/b", [...], pivot=)` · `join([...])` | instancing, hierarki, gabung tanpa boolean |
| `deform(...)` | tekuk/pilin/tirus (lihat `spec sculta`) |
| `units("mm")` · `del("name")` | satuan / hapus part |

## Material

```
part | mat("steel", metallic=1, roughness=0.3)
part | mat(color=(0.8, 0.1, 0.1), roughness=0.6)     # sRGB 0..1
part | mat(color="#cc1a1a")
```

Preset: `steel brushed_steel chrome aluminum gold brass copper glass water plastic rubber ceramic wood walnut marble concrete fabric neon`.
Opsi lanjutan: `metallic`, `roughness`, `color`, tekstur (`texture=`, `rough_tex=`, `bump_tex=`, `tscale=`), `subsurface`, `emission`, `clearcoat`, `shader=` (prosedural: kayu, marmer, bata, air `ripple`, dll).
Satu part = satu material. `add`/`cut` mempertahankan material part utama (material tool hilang → warning).

## Lampu, kamera, render

```
world(physical=2, sun=(-0.5,-1,0.35))                    # langit fisik + matahari (opsional)
world(physical=2, sun=(-0.5,-1,0.35)) / world(sun=...)
light("area"|"point"|"spot"|"sun", at=, look=|dir=, power=W, size=)
camera(at, look, fov=40)
render(size=(1280,720), spp=64)                          # spp default 32
render(transparent=true)                                 # PNG RGBA untuk komposit
```

- Default: rig studio + kamera membingkai part + lantai di bawah part terendah.
- `power` dalam watt dan berkurang dengan jarak: ~10 W untuk area light 0,5 m dari part kecil; 300 W di 2–3 m untuk meja; `world(sun=...)` untuk luar ruang.
- `light(at=[p1, p2, ...])` membuat banyak lampu sekaligus; tiap lampu mendapat `power` penuh.
- Render CPU: 1280×720 spp 128 bisa belasan detik sampai menit (tergantung scene).

## Animasi

`render(frames=48, fps=24)` menjalankan ulang skrip tiap frame dengan `t` (detik) dan `frame`.
Contoh gerak: `| rot(0, 0, 90 * t)`.

## Pitfalls (dari `bob spec`)

- `cyl(1, 2)` membentang z −1..1 — pakai `z0=0` agar berdiri di lantai.
- Cutter harus menembus penuh atau menyisakan kulit tipis (part tidak watertight).
- Solid yang hanya bersentuhan di tepi tidak watertight — buat overlap.
- Setelah `add`/`cut`, bentuk bulat bisa tampak facet — akhiri dengan `| smooth()`.
- Untuk body berongga: buat lubang/cavity setelah handle ditambahkan.
- Outline `extrude2d`/`revolve` yang self-crossing ditolak oleh `--strict` (default).
- Part dengan material tak dikenal → warning; gunakan preset atau `color=`.

## Contoh siap pakai

Vas (`bob/skills/bob/SKILL.md`):

```
vase = revolve(spline([(0,0), (0.05,0), (0.09,0.06), (0.06,0.18), (0.035,0.24), (0.045,0.28)], 8), segs=64)
  | shell(0.003) | smooth() | mat("ceramic", color=(0.485,0.626,0.798))
render(size=(800,800), spp=64)
```

Rumah + halaman (scene):

```
house = box(6, 4, 3, z0=0) | add(extrude2d([(-3.2,0), (3.2,0), (3,2)], 0, 4.4) | rot(90,0,0) | move(0,2.2,3))
  | cut(box(1, 1, 2, at=(0,-2,1)))
  | mat(color=(0.931,0.906,0.854), roughness=0.9)
lawn = box(40, 40, 0.1, z0=-0.1) | mat(color=(0.537,0.701,0.424), roughness=1)
world(physical=2, sun=(-0.5,-1,0.35))
camera((12,-14,4), (0,0,2), fov=40)
render(size=(1280,720), spp=64)
```

Meja (lihat `models/meja-walnut/meja-walnut.pipe` untuk versi lengkap dengan `smooth()`):

```
_leg = cyl(0.03, 0.72, z0=0)
table = box(1.2, 0.8, 0.04, z0=0.7) | bevel(vertical, 0.05, segs=6)
  | add(_leg, at=[(x,y,0) for x in (-0.5,0.5) for y in (-0.3,0.3)]) | mat("walnut") | smooth()
light("area", at=(-2,-3,4), look=(0,0,0), power=600, size=1)
camera((2,-2.5,1.8), (0,0,0.4), fov=35)
render(size=(1280,720), spp=128)
```

Lebih banyak: `bob/examples/` (teapot, office_chair, bicycle, acoustic_guitar, table_lamp, sneaker, v8_engine, interior_table, outdoor_sun_sky, dll).
