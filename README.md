# ⏳ Teka-Teki Kloning Waktu (*Time-Loop Puzzle*)

Game puzzle-platformer temporal deterministik yang dibuat di atas **Godot Engine 4 (GDScript)**. Pemain merancang koreografi aksi singkat bersama versi masa lalu dirinya sendiri untuk memecahkan ruangan puzzle yang mustahil diselesaikan sendirian.

---

## 🎮 Kontrol Permainan

| Tombol | Fungsi |
| :--- | :--- |
| **A / D** atau **Panah Kiri / Kanan** | Bergerak ke Kiri / Kanan |
| **Spasi / W / Panah Atas** | Melompat (dengan *Coyote Time* & *Jump Buffer*) |
| **E / F** | Interaksi / Tekan Tombol Manual |
| **R** | **Manual Rewind:** Putar balik putaran saat ini langsung tanpa menunggu timer habis |
| **Z** | **Undo Last Clone:** Batalkan klon terakhir dan ulangi putaran tersebut |
| **X** | **Reset Chamber:** Bersihkan semua klon dan kembalikan posisi objek Chrono-Immune ke awal |

---

## 🏛️ Arsitektur & Penyempurnaan yang Diterapkan

Proyek ini telah menyempurnakan konsep awal dari hasil diskusi:

1. **Penanganan Paradoks Nyata (*Soft Glitch Collision*):**
   - Pada playback klon, posisi tidak lagi sekadar diteleportasi secara naif. Jika seorang pemain di garis waktu baru menutup pintu atau menaruh kubus di jalur klon lama, klon mendeteksi tabrakan melalui `move_and_collide(..., test_only=true)`.
   - Klon yang terhalang masuk ke mode `is_paradoxed`: berhenti bergerak, memicu animasi getar glitch statis, mengeluarkan efek suara glitch, dan memberikan peringatan pada HUD tanpa memicu Game Over yang menyebalkan.
2. **Platforming "Tangga Manusia":**
   - Kepala setiap klon dilengkapi dengan *one-way collision shelf*. Pemain aktif dapat melompat dan mendarat di atas kepala klon masa lalu sebagai pijakan tangga tanpa takut tenggelam atau terpental.
3. **Perekaman Status Objek Terikat Waktu (*Time-Bound Entities*):**
   - Sakelar (`TimeBoundSwitch`), Pintu Geser (`TimeBoundDoor`), dan Laser (`TimeBoundLaser`) merekam statusnya tiap tick dan berputar mundur secara visual dan fungsional saat fase rewind berlangsung.
4. **Massa Kebal Waktu (*Chrono-Immune Box*):**
   - Kotak logam berat (`ChronoBox`) dapat didorong oleh pemain maupun klon. Posisinya **tidak berputar mundur** saat rewind, memungkinkan strategi penghematan kuota klon.
5. **Aturan Superhot (*Frozen Time on Start*):**
   - Di awal setiap putaran, timer membeku pada `00.00` dan semua klon diam di titik awal hingga pemain menekan tombol gerak pertama.
6. **Audio & Visual Mandiri (*Zero External Assets Dependency*):**
   - Visual karakter, pintu, sakelar, dan platform dirender secara prosedural dengan 60 FPS crisp vectors.
   - Efek suara disintesis secara runtime via `ProceduralAudio.gd` (suara lompat, mendarat, sakelar, detak jam, rewind whoosh, buzzer paradoks, fanfare kemenangan).
   - Layar Rewind dilengkapi shader VCR retro (scanlines, chromatic aberration, tape jitter, vignette).

---

## 🗺️ 4 Chamber Bawaan

1. **Chamber 1 — Echo Dasar:** Mempelajari ritme penahanan sakelar berjarak jauh.
2. **Chamber 2 — Tangga Manusia:** Memanfaatkan klon sebagai pijakan untuk melompat ke platform tebing tinggi.
3. **Chamber 3 — Massa Temporal:** Memindahkan kubus *Chrono-Immune* ke atas pelat penekan untuk membebaskan klon di putaran berikutnya.
4. **Chamber 4 — Sinkronisasi Penuh:** Kombinasi 2 sakelar waktu, 1 pintu geser, dan 1 laser pemotong yang harus dinonaktifkan pada jendela waktu yang presisi.

---

## 🚀 Cara Menjalankan

1. **Melalui Batch Script:** Cukup klik dua kali file `Run_Game.bat`.
2. **Melalui Godot Editor:** Buka Godot 4.x, pilih `Import`, lalu arahkan ke folder proyek ini.
