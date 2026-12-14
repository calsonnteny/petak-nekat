# Petak Nekat — Tahap 1

Roguelike catur 5x5 buatan sendiri. Godot 4 + GDScript, logika terpisah dari tampilan.

## Yang sudah dipasang

- Godot 4.8 stable: `/home/calson/Godot/Godot_v4.8-stable_linux.x86_64`
- Addon GUT 9.6.1: `res://addons/gut` (sudah aktif di `project.godot`)
- Proyek: `/home/calson/Games/gambonanza`

Kalau ingin membuka di editor Godot: File > Open, pilih `project.godot`.

## Menjalankan test

```bash
./run_tests.sh
```

Atau manual:

```bash
GODOT=/home/calson/Godot/Godot_v4.8-stable_linux.x86_64
"$GODOT" --headless --path . -s res://addons/gut/gut_cmdln.gd -- -gdir=res://test -gexit
```

Test memakai mode headless, jadi tidak perlu jendela.

## Isi tahap 1

- `scripts/board.gd` — logika papan 5x5 dan aturan gerak.
- `test/test_board.gd` — 18 test GUT.
- `project.godot` — pengaturan proyek dan plugin GUT.

Yang sudah ada: papan 5x5, dua pemain, gerak pion/rook/bishop/queen,
penangkap, pion menjadi ratu di baris ujung, giliran, giliran lewat
kalau tidak ada langkah sah, kemenangan kalau satu pihak kehilangan
semua bidak, dan aturan 30 gerakan tanpa makan (bandingkan nilai bidak).

Belum ada tampilan/klik mouse (tahap 2), cadangan bidak (tahap 4),
koin/toko/Jimat (tahap 5), dan AI (tahap 3).

## Cara membaca kode secara sederhana

- `cells` adalah papan 5 baris x 5 kolom. Setiap kotak bernilai `null`
  (kosong) atau dictionary `{"type": bidak, "player": 1/2}`.
- `get_moves()` mengembalikan daftar langkah yang boleh dibidak.
  Pion maju satu langkah dan menangkap menyilang; rook/bishop/queen
  bergerak melintang sampai berhenti di bidak sendiri atau menembus
  bidak lawan.
- `try_move()` mengubah papan, membuang bidak yang tertangkap,
  memindahkan giliran, dan memberi tahu apakah pion memanas menjadi ratu.
- `winner()` mengecek apakah salah pihak kehilangan semua bidak, atau
  sudah 30 gerakan tanpa makan lalu membandingkan total nilai bidak.

## Tugas kecil untukmu

Buka `scripts/board.gd`, cari fungsi `_add_pawn_moves()`, lalu coba
ubah pion supaya bisa melangkah dua kotak di kotak awal (baris 3 untuk
pemain 1, baris 1 untuk pemain 2). Jangan lupa tambah test di
`test/test_board.gd` dan jalankan `./run_tests.sh`. Kalau test gagal, kembalikan kode
ke semula dulu, lalu coba lagi.