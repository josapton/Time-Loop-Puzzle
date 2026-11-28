# ⏳ Teka-Teki Kloning Waktu (*Time-Loop Puzzle*)

Game puzzle-platformer temporal deterministik yang dibuat di atas **Godot Engine 4 (GDScript)**. Pemain merancang koreografi aksi singkat bersama versi masa lalu dirinya sendiri untuk memecahkan ruangan teka-teki yang mustahil diselesaikan sendirian.

---

## 🎮 Kontrol Permainan

| Tombol | Fungsi |
| :--- | :--- |
| **A / D** atau **Panah Kiri / Kanan** | Bergerak ke Kiri / Kanan |
| **Spasi / W / Panah Atas** | Melompat (dengan *Coyote Time*, *Jump Buffer*, & pijakan kepala klon) |
| **E / F** | **Chrono Shield:** Mengangkat perisai energi untuk memantulkan sinar laser |
| **R** | **Manual Rewind:** Putar balik putaran saat ini langsung tanpa menunggu timer habis |
| **Z** | **Undo Last Clone:** Batalkan klon terakhir dan ulangi putaran tersebut |
| **X** | **Reset Chamber:** Bersihkan semua klon dan kembalikan seluruh objek ke posisi awal |
| **ESC** | Kembali ke Daftar Chamber |

---

## 🚀 Mekanika Utama

1. **Tangga Manusia & Pijakan Kepala Klon:**
   - Pemain aktif dapat berdiri di atas kepala klon masa lalu dan otomatis ikut terangkat secara mulus saat klon bergerak atau melompat, dengan dorongan lompatan terukur untuk menjangkau tebing tinggi.
2. **Balok Terikat Waktu (*Time-Bound Recorded Physics*):**
   - Kotak logam berat (`ChronoBox`) ikut merekam lintasannya setiap *physics tick* dan **berputar mundur saat *rewind***. Di putaran berikutnya, klon masa lalu mendorong balok secara nyata dan *real-time* (misalnya masuk ke jalur laser mematikan).
3. **Sakelar Pegas, Tuas *Toggle*, Lift & Kabel Energi:**
   - Tersedia pelat tekan (*momentary*), sakelar pengunci (*toggle*), platform lift bergerak (`TimeBoundLift`), serta kabel sirkuit bercahaya (`EnergyWire`) yang menunjukkan aliran daya dari sakelar/sensor ke pintu, laser, atau lift.
4. **Perisai Pemantul & Sensor Optik:**
   - Menahan **`[E]`** mengangkat perisai di depan karakter/klon untuk membelokkan sinar `ReflectiveLaser` ke `LaserSensor` sesuai arah hadap.
5. **Penanganan Paradoks (*Soft Glitch*):**
   - Jika jalur klon terhalang oleh pintu yang tertutup di *timeline* baru, klon membeku di tempat dengan efek *glitch*, partikel, dan getaran kamera ringan tanpa memutus permainan.
6. **Menu Utama, Pilihan Chamber & Rating Bintang:**
   - Progres tiap *chamber*, target **Par Klon** (1–3 `★`), serta rekor waktu tersimpan otomatis ke `user://save_data.json`.
7. **Audio & Efek Prosedural:**
   - Efek suara dan *ambient synth pad* disintesis langsung saat runtime via `ProceduralAudio.gd` tanpa aset audio eksternal, dilengkapi shader *rewind* VCR dan partikel dinamis.

---

## 🗺️ 7 Chamber Teka-Teki Lengkap

1. **Chamber 1 — Echo Dasar:** Mempelajari sinkronisasi penahanan sakelar jarak jauh untuk membuka pintu yang tersegel ke langit-langit.
2. **Chamber 2 — Roket Manusia:** Menggunakan klon sebagai pijakan dan dorongan lompatan untuk mencapai tebing tinggi.
3. **Chamber 3 — Massa Temporal:** Mendorong balok terikat waktu masuk ke jalur laser mematikan untuk memadamkan penghalang, lalu bekerja sama dengan klon membuka pintu keluar.
4. **Chamber 4 — Anyaman Waktu:** Estafet dua klon menembus dua gerbang laser berurutan secara sinkron.
5. **Chamber 5 — Paradoks Master:** Menggabungkan balok pendorong, gerbang laser, dan tebing tinggi.
6. **Chamber 6 — Lift & Tuas:** Memadukan sakelar pengunci (*toggle*) dan lift pengangkut temporal menuju balkon atas.
7. **Chamber 7 — Perisai Cahaya:** Menggunakan perisai klon **`[E]`** di platform untuk memantulkan laser vertikal ke sensor pintu keluar.

---

## 🛠️ Cara Menjalankan

1. Buka **Godot Engine 4.x** (versi yang digunakan: **Godot 4.7.2**).
2. Pilih **Import**, arahkan ke file `project.godot` di folder proyek ini.
3. Tekan **F5** (*Run Project*) untuk memulai dari Menu Utama.
