#!/usr/bin/env bash
# MCFestOS ISO build scripti — Arch Linux (veya archlinux konteyneri) icinde, root ile calisir.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID -eq 0 ]] || { echo "root olarak calistir: sudo ./build.sh"; exit 1; }
command -v mkarchiso >/dev/null || { echo "archiso yok: pacman -S archiso rsync"; exit 1; }

RELENG=/usr/share/archiso/configs/releng
PROFILE="$PWD/build/profile"
WORK=/tmp/mcfestos-work
OUT="$PWD/out"
rm -rf "$PWD/build" "$WORK"; mkdir -p "$PROFILE" "$OUT"

echo "==> releng profili kopyalaniyor"
cp -a "$RELENG/." "$PROFILE/"

echo "==> overlay uygulaniyor"
rsync -a overlay/airootfs/ "$PROFILE/airootfs/"
AIR="$PROFILE/airootfs"

# GitHub web yuklemesi nokta ile baslayan dosyalari atlar; dot-* adlarini gercek adlara cevir
find "$AIR/etc/skel" -depth -name "dot-*" | while read -r p; do
  mv "$p" "$(dirname "$p")/.${p##*/dot-}"
done

echo "==> paketler"
clean() { grep -vE '^\s*(#|$)' "$1"; }
printf '\n' >> "$PROFILE/packages.x86_64"
clean packages/desktop.txt >> "$PROFILE/packages.x86_64"

echo "==> multilib aciliyor (wine 32-bit bagimliliklari)"
sed -i '/^#\[multilib\]/{s/^#//;n;s/^#//}' "$PROFILE/pacman.conf"
grep -q '^\[multilib\]' "$PROFILE/pacman.conf" || { echo "multilib acilamadi"; exit 1; }

echo "==> kurulum dosyalari"
mkdir -p "$AIR/usr/share/mcfest"
cp "$PROFILE/pacman.conf" "$AIR/usr/share/mcfest/pacman.conf"
{ clean packages/base.txt; clean packages/desktop.txt; } | sort -u > "$AIR/usr/share/mcfest/target-packages.txt"

echo "==> ikon temasi / duvar kagidi"
ICON_THEME=Papirus-Dark
if [[ -d assets/icons/Win11 ]]; then
  [[ -f assets/icons/Win11/index.theme ]] || echo "UYARI: assets/icons/Win11/index.theme yok, tema calismayabilir (assets/README.md'ye bak)"
  mkdir -p "$AIR/usr/share/icons"
  cp -a assets/icons/Win11 "$AIR/usr/share/icons/"
  ICON_THEME=Win11
fi
echo "    ikon temasi: $ICON_THEME"
grep -rl '@ICON_THEME@' "$AIR/etc/skel" | xargs -r sed -i "s/@ICON_THEME@/$ICON_THEME/g"
for f in assets/wallpaper.jpg assets/wallpaper.jpeg assets/wallpaper.png; do
  [[ -f $f ]] && install -Dm644 "$f" "$AIR/usr/share/backgrounds/mcfest-wallpaper"
done

echo "==> servisler"
SD="$AIR/etc/systemd/system"
mkdir -p "$SD/multi-user.target.wants"
# releng'in networkd/iwd kurulumu NetworkManager ile cakisir, kaldir
find "$SD" -type l \( -lname '*systemd-networkd*' -o -lname '*iwd*' \) -delete
ln -sf /etc/systemd/system/mcfest-liveuser.service "$SD/multi-user.target.wants/mcfest-liveuser.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$SD/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/NetworkManager-dispatcher.service "$SD/dbus-org.freedesktop.nm-dispatcher.service"
ln -sf /usr/share/zoneinfo/Europe/Istanbul "$AIR/etc/localtime"

echo "==> profiledef"
sed -i 's/^iso_name=.*/iso_name="mcfestos"/; s/^iso_label=.*/iso_label="MCFESTOS_$(date +%Y%m)"/; s/^iso_publisher=.*/iso_publisher="MCFest"/; s/^iso_application=.*/iso_application="MCFestOS Live\/Kurulum"/' "$PROFILE/profiledef.sh"
sed -i '/^file_permissions=(/a\  ["/usr/local/bin/mcfest-install"]="0:0:755"\n  ["/etc/sudoers.d/10-wheel"]="0:0:440"' "$PROFILE/profiledef.sh"

echo "==> mkarchiso"
mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"
echo "Bitti: $(ls -1 "$OUT"/*.iso)"
