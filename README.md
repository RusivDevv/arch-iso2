# MCFestOS — Aşama 1

Arch tabanlı, düşük sistemler için hafif masaüstü (labwc + waybar + Wine).

## Neler var
- archiso tabanlı ISO (canlı oturum + `mcfest-install` kurucu)
- Wayland: labwc (pencere yöneticisi), Win11 tarzı ortalı görev çubuğu (waybar), başlat/arama (fuzzel)
- Masaüstü sağ tık menüsü: `~/.config/labwc/menu.xml`
- Dosya yöneticisi: pcmanfm-qt (GEÇİCİ, Aşama 2'de kendi Explorer'ımız gelecek)
- .exe: Wine + binfmt_misc, çift tık / terminalden direkt çalışır
- Türkçe klavye (trq), Europe/Istanbul, tr_TR.UTF-8
- Kısayollar: Win+Enter terminal, Win+E dosyalar, Win+Boşluk başlat, Win+L kilit, PrtSc ekran görüntüsü

## ISO üretme
1) Arch Linux içinde (VM olabilir): `pacman -S archiso rsync` → `sudo ./build.sh` → `out/mcfestos-*.iso`
2) Arch yoksa: repoyu GitHub'a at, Actions sekmesinden "build-iso" çalıştır, artifact olarak ISO'yu indir.

## Test
Önce VirtualBox/QEMU'da dene (2 GB RAM, EFI kapalıysa BIOS mod). USB'ye yazmak için Rufus (DD modu).
Canlı oturum otomatik masaüstüne girer. Kurmak için terminalde: `mcfest-install` (diski siler!).

## Bilinen sınırlar
- HD 5670 Vulkan desteklemez → DXVK çalışmaz, Wine OpenGL (WineD3D) ile gider.
- Tarayıcı dahil değil (RAM/ISO boyutu için). İstersen ekleriz.
- Sorun çıkarsa labwc `environment` dosyasına `WLR_RENDERER=pixman` ekleyip dene.
- RAM ölçümü: `free -m`.
