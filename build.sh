#!/bin/sh
# evrak-takip/index.html (Claude içindeki sürüm) dosyasından telefon sitesini üretir.
# Kullanım: sh build.sh
set -e
cd "$(dirname "$0")"
SRC=../evrak-takip/index.html
{
cat <<'EOF'
<!DOCTYPE html>
<html lang="tr">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="robots" content="noindex, nofollow">
<meta name="description" content="İnşaat projelerinin ruhsata giden evrak takibi">
<meta name="theme-color" content="#00a86b">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Ruhsat Yolu">
<meta name="apple-mobile-web-app-status-bar-style" content="default">
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" type="image/png" href="icon-192.png">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<title>Ruhsat Yolu</title>
<!-- Ortak veritabanı (Supabase). Bu anahtar herkese açık olacak şekilde tasarlanmıştır;
     verileri giriş ve veritabanı kuralları korur. Gizli anahtar burada YOKTUR. -->
<script>window.RY_CLOUD={url:'https://lizomlfsjevjlskxkdvi.supabase.co',key:'sb_publishable_aQ_SsqwNgIELhM45yPn1ow_Qgt62cyo',ofis:'ruhsatyolu-ofis@example.com'};</script>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/dist/umd/supabase.js"></script>
EOF
# Kaynağın ilk iki satırı (charset ve title) yukarıda zaten var.
tail -n +3 "$SRC"
cat <<'EOF'
<script>if('serviceWorker' in navigator)window.addEventListener('load',()=>navigator.serviceWorker.register('sw.js').catch(()=>{}));</script>
EOF
} > index.html
echo "index.html hazır"
