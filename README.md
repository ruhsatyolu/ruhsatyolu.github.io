# Ruhsat Yolu

İnşaat projelerinin ruhsata giden yolda nerede olduğunu, hangi evrakın beklendiğini ve kimin ilgilendiğini gösteren evrak takip uygulaması.

**Ortak sürüm:** Uygulamaya e-posta ve şifreyle girilir. Projeler, evraklar ve yüklenen belgeler ortak veritabanında (Supabase, Frankfurt) saklanır; yalnızca kullanıcı listesindeki ofis çalışanları görebilir. Biri değişiklik yapınca diğer telefonlar kendiliğinden güncellenir.

## Kullanıcılar

- Kullanıcıları yönetici, uygulamadaki **Hesap ve kullanıcılar** sayfasından ekler ve geçici şifre verir.
- Herkes kendi şifresini **Hesap** sayfasından değiştirir.
- Şifresini unutan kişiye yönetici aynı sayfadan yeni şifre verir.
- Dışarıdan kendi kendine kayıt olmak kapalıdır.

## Telefona kurmak

- **Android (Chrome):** Siteyi açın → sağ üstteki ⋮ menü → **Ana ekrana ekle** veya **Uygulamayı yükle**.
- **iPhone (Safari):** Siteyi açın → alttaki **Paylaş** düğmesi → **Ana Ekrana Ekle**.

## Dosyalar

- `index.html`: Uygulamanın kendisi (`build.sh` ile üretilir)
- `supabase/kurulum.sql`: Veritabanı tabloları ve erişim kuralları
- `supabase/functions/uye-yonet`: Yöneticinin kullanıcı eklemesi ve şifre vermesi için sunucu fonksiyonu
- `manifest.webmanifest`, `icon-*.png`, `apple-touch-icon.png`: Telefonda uygulama gibi görünmesi için
- `sw.js`: İnternet yokken de uygulamanın açılmasını sağlar (veriler önbelleğe alınmaz)
- `build.sh`: Kaynak dosyadan bu siteyi üretir

Sitedeki `sb_publishable_…` anahtarı herkese açık olacak şekilde tasarlanmıştır; verileri giriş ve veritabanı kuralları korur. Gizli anahtarlar bu depoda yoktur.

Site arama motorlarında listelenmez (`noindex`).
