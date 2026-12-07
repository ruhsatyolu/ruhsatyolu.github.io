# Ruhsat Yolu

İnşaat projelerinin ruhsata giden yolda nerede olduğunu, hangi evrakın beklendiğini ve kimin ilgilendiğini gösteren evrak takip uygulaması.

**Deneme sürümü:** Uygulama boş açılır. Girilen bilgiler yalnızca kullanılan cihazda saklanır, başka cihazlar göremez. Gerçek, kişisel bilgi içeren belge yüklemeyin.

## Telefona kurmak

- **Android (Chrome):** Siteyi açın → sağ üstteki ⋮ menü → **Ana ekrana ekle** veya **Uygulamayı yükle**.
- **iPhone (Safari):** Siteyi açın → alttaki **Paylaş** düğmesi → **Ana Ekrana Ekle**.

Simge ana ekrana gelir ve uygulama gibi tam ekran açılır.

## Dosyalar

- `index.html`: Uygulamanın kendisi (`build.sh` ile üretilir)
- `manifest.webmanifest`: Telefonda uygulama gibi görünmesi için ad, renk ve simgeler
- `sw.js`: İnternet yokken de son sürümün açılmasını sağlar
- `icon-*.png`, `apple-touch-icon.png`: Ana ekran simgeleri
- `build.sh`: Claude içindeki sürümden bu siteyi üretir

Site arama motorlarında listelenmez (`noindex`); yalnızca bağlantıyı bilenler açar.
