# ⚙️ WSM - Wels Script Manager

<div align="center">

**Script Manager untuk GTA SA Mobile (SAMP) berbasis MonetLoader**  
Kelola semua script kamu langsung dari dalam game dengan UI yang clean.

</div>

---

## ✨ Fitur

| Fitur | Keterangan |
|-------|------------|
| 🔄 **Reload All Scripts** | Reload semua script MonetLoader sekaligus dalam satu klik |
| 🔃 **Refresh List** | Perbarui daftar script yang sedang berjalan |
| ✕ **Stop All** | Hentikan semua script aktif |
| ↺ **Reload Per Script** | Reload satu script tertentu dari daftar |
| ✕ **Stop Per Script** | Hentikan satu script tertentu |
| 🖱️ **Draggable Window** | Menu bisa dipindah-pindah di layar |
| 💬 **Status Bar** | Notifikasi hasil aksi langsung di bawah menu |
| 🎨 **Smooth Fade Animasi** | Menu muncul/hilang dengan animasi fade |

---

## 📋 Requirement

- GTA San Andreas Mobile
- [MonetLoader](https://monetloader.com) versi terbaru
- Script ini ditempatkan di folder `moonloader/` atau folder script MonetLoader kamu

---

## 🚀 Cara Install

1. Download file `WSM_ScriptManager.lua`
2. Pindahkan ke folder script MonetLoader kamu:
   ```
   /Android/Media/Monetloader/scripts/WSM_ScriptManager.lua
   ```
   atau sesuai path MonetLoader di device kamu
3. Masuk game → join server SAMP
4. Ketik `/wsm` di chat untuk membuka menu

---

## 🎮 Cara Pakai

```
/wsm          → Buka / tutup menu WSM
```

### Tombol di dalam menu:

```
[ ↺ RELOAD ALL SCRIPTS ]   → Reload semua script aktif sekaligus
[ ⟳ REFRESH LIST ]         → Perbarui daftar script
[ ✕ STOP ALL ]             → Hentikan semua script

Per baris script:
  [ ↺ ]  → Reload script itu saja
  [ ✕ ]  → Stop / unload script itu saja
```

---

## 🖼️ Preview UI

```
╔══════════════════════════════════════════════╗
║  ⚙  WSM - Wels Script Manager  v1.0      [✕] ║
╠══════════════════════════════════════════════╣
║  [ ↺  RELOAD ALL SCRIPTS                  ]  ║
║  [ ⟳  REFRESH LIST    ] [ ✕  STOP ALL    ]  ║
╠══════════════════════════════════════════════╣
║  LOADED SCRIPTS (3)                          ║
║  ● CheckPoint_Sound_Mobile    [ ↺ ] [ ✕ ]   ║
║  ● AutoLogin                  [ ↺ ] [ ✕ ]   ║
║  ● AntiAfk                    [ ↺ ] [ ✕ ]   ║
╠══════════════════════════════════════════════╣
║  Credit: @Wels  |  /wsm untuk toggle         ║
╚══════════════════════════════════════════════╝
```

---

## 🛠️ Konfigurasi

Buka file `WSM_ScriptManager.lua`, edit bagian `CONFIG` di baris atas:

```lua
local CONFIG = {
    cmd      = "wsm",       -- ganti command jika mau, misal "sm" atau "menu"
    version  = "v1.0",      -- versi (bebas diedit)
    credit   = "@Wels",     -- nama credit

    -- Ukuran & posisi awal window
    win_x    = 200,         -- posisi X awal menu
    win_y    = 150,         -- posisi Y awal menu
    win_w    = 360,         -- lebar menu (pixel)
    win_h    = 400,         -- tinggi menu (pixel)
}
```

---

## 📁 Struktur File

```
WSM-ScriptManager/
├── WSM_ScriptManager.lua    ← script utama, taruh di folder MonetLoader
└── README.md                ← dokumentasi ini
```

---

## ⚠️ Catatan

- Script ini **tidak mengirim data apapun ke server** — murni client-side
- Fungsi `RELOAD ALL` akan merestart semua script, termasuk script yang sedang aktif
- Menu otomatis hilang jika kamu tutup dengan tombol `✕` atau ketik `/wsm` lagi
- Cursor mouse otomatis aktif saat menu terbuka dan nonaktif saat ditutup

---

## 📜 Changelog

### v1.0
- Rilis pertama
- Fitur: Reload All, Stop All, Refresh List, Reload/Stop per script
- UI: Draggable window, status bar, fade animation

---

## 👤 Credit

**Made with ❤️ by [@Wels](https://github.com/Wels)**  
Platform: GTA SA Mobile SAMP — MonetLoader Lua Scripting

---

<div align="center">
<sub>© 2026 @Wels — Free to use, credit appreciated.</sub>
</div>
