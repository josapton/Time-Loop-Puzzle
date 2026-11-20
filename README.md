# ⏳ Teka-Teki Kloning Waktu (*Time-Loop Puzzle*)

Game puzzle-platformer temporal deterministik yang dibuat di atas **Godot Engine 4 (GDScript)**. Pemain merancang koreografi aksi singkat bersama versi masa lalu dirinya sendiri untuk memecahkan ruangan puzzle yang mustahil diselesaikan sendirian.

---

## 🎮 Kontrol Permainan

| Tombol | Fungsi |
| :--- | :--- |
| **A / D** atau **Panah Kiri / Kanan** | Bergerak ke Kiri / Kanan |
| **Spasi / W / Panah Atas** | Melompat (dengan *Coyote Time*, *Jump Buffer*, & *Rocket Boost*) |
| **E / F** | Interaksi / Dorong Kubus / Tekan Tombol Manual |
| **R** | **Manual Rewind:** Putar balik putaran saat ini langsung tanpa menunggu timer habis |
| **Z** | **Undo Last Clone:** Batalkan klon terakhir dan ulangi putaran tersebut |
| **X** | **Reset Chamber:** Bersihkan semua klon dan kembalikan posisi objek Chrono-Immune ke awal |

---

## 🚀 Mekanika Utama yang Disempurnakan

1. **Tangga Bergerak & Roket Manusia (*Human Elevator & Momentum Boost*):**
   - Saat klon masa lalu bergerak atau melompat, pemain aktif yang berada di atas kepalanya akan **otomatis ikut terangkat naik secara mulus**.
   - Jika pemain melompat tepat di puncak lompatan klon, pemain akan mendapatkan momentum dorongan roket vertikal (**+22% daya lompat ekstra**) untuk mencapai tebing tinggi yang mustahil digapai sendirian!
2. **Penghalang Pintu Menyeluruh (*Full-Height Sealed Chambers*):**
   - Seluruh pintu geser kini tersambung ke dinding penyekat solid (*Divider Wall*) yang mencapai langit-langit. Pintu **mustahil dilompati dari atas** dan wajib dibuka menggunakan sakelar.
3. **Deteksi Sakelar Ganda (*Zero-Fail Switch Activation*):**
   - Sakelar memeriksa *overlapping bodies* fisik serta *geometric proximity*. Klon, pemain aktif, maupun kubus logam yang berdiri di atas pelat dijamin 100% mengaktifkan sakelar tanpa risiko *missed physics frame*.
4. **Massa Kebal Waktu (*Chrono-Immune Box*):**
   - Kotak logam berat (`ChronoBox`) dapat didorong oleh pemain maupun klon. Posisinya **tidak berputar mundur** saat rewind, memungkinkan strategi penghematan kuota klon.
5. **Penanganan Paradoks Nyata (*Soft Glitch Collision*):**
   - Jika jalur klon terhalang oleh pintu yang tertutup di timeline baru, klon akan membeku di tempat dengan animasi getar statis dan suara interferensi temporal.
6. **Audio & Visual Prosedural:**
   - 100% efek suara disintesis secara runtime via `ProceduralAudio.gd` (suara lompat, mendarat, sakelar, detak jam cepat saat $\le 3\text{ detik}$, *whoosh rewind*, *buzzer paradox*, dan *victory fanfare*).
   - Layar *rewind* dilengkapi shader retro VCR dengan *scanlines*, *chromatic aberration*, dan *bluish vignette*.

---

## 🗺️ 5 Chamber Teka-Teki Lengkap

1. **Chamber 1 — Echo Dasar:** Mempelajari ritme penahanan sakelar berjarak jauh untuk membuka pintu yang terkunci rapat ke atap.
2. **Chamber 2 — Roket Manusia:** Tebing vertikal setinggi 202 piksel. Klon 1 melompat di bawah tebing pada detik ke-3, pemain menunggangi kepala Klon 1, ikut terangkat ke udara, lalu meluncur ke atas tebing!
3. **Chamber 3 — Estafet Massa Temporal:** Mendorong kubus *Chrono-Immune* dari rak atas hingga jatuh menimpa sakelar di bawah. Di putaran berikutnya, kubus sudah berada di atas sakelar sejak detik ke-0!
4. **Chamber 4 — Anyaman Waktu:** Dua laser keamanan mematikan (Merah & Biru) dengan zona aman *airlock* di tengah. Klon 1 memadamkan Laser Merah di detik 2–6, Klon 2 memadamkan Laser Biru di detik 6–10, dan pemain melakukan *heist run* menembus kedua laser secara berurutan!
5. **Chamber 5 — Paradoks Master (Grand Finale):** Ujian pamungkas yang menggabungkan kubus *Chrono-Immune*, pemadaman laser, lompatan elevator klon, dan pengaktifan sakelar reaktor dimensi untuk membuka portal kemenangan akhir!

---

## 🚀 Cara Menjalankan

1. **Melalui Batch Script:** Cukup klik dua kali file `Run_Game.bat`.
2. **Melalui Godot Editor:** Buka Godot 4.x, pilih `Import`, lalu buka file `project.godot`.
