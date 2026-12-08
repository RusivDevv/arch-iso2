# Assets

- `assets/icons/Win11/`  → Windows 11 ikon paketini buraya koy. Klasör yapısı freedesktop
  ikon temasi olmalı (içinde `index.theme` + `scalable/apps`, `48x48/apps`... gibi klasörler).
  Paketin sadece düz .ico/.png yığını ise önce bu yapıya çevirmek gerekir (sonraki aşamada araç yazarız).
  Build sırasında otomatik algılanır; yoksa Papirus-Dark kullanılır.
- `assets/wallpaper.jpg` (veya .png) → masaüstü duvar kağıdı. Yoksa düz koyu renk.
