# Ruhsat Yolu

Ä°nÅŸaat projelerinin ruhsata giden yolda nerede olduÄŸunu, hangi evrakÄ±n beklendiÄŸini ve kimin ilgilendiÄŸini gÃ¶steren evrak takip uygulamasÄ±.

**Deneme sÃ¼rÃ¼mÃ¼:** TÃ¼m projeler, malikler ve belgeler Ã¶rnektir. DeÄŸiÅŸiklikler yalnÄ±zca kullanÄ±lan cihazda saklanÄ±r. GerÃ§ek, kiÅŸisel bilgi iÃ§eren belge yÃ¼klemeyin.

## Telefona kurmak

- **Android (Chrome):** Siteyi aÃ§Ä±n â†’ saÄŸ Ã¼stteki â‹® menÃ¼ â†’ **Ana ekrana ekle** veya **UygulamayÄ± yÃ¼kle**.
- **iPhone (Safari):** Siteyi aÃ§Ä±n â†’ alttaki **PaylaÅŸ** dÃ¼ÄŸmesi â†’ **Ana Ekrana Ekle**.

Simge ana ekrana gelir ve uygulama gibi tam ekran aÃ§Ä±lÄ±r.

## Dosyalar

- `index.html`: UygulamanÄ±n kendisi (`build.sh` ile Ã¼retilir)
- `manifest.webmanifest`: Telefonda uygulama gibi gÃ¶rÃ¼nmesi iÃ§in ad, renk ve simgeler
- `sw.js`: Ä°nternet yokken de son sÃ¼rÃ¼mÃ¼n aÃ§Ä±lmasÄ±nÄ± saÄŸlar
- `icon-*.png`, `apple-touch-icon.png`: Ana ekran simgeleri
- `build.sh`: Claude iÃ§indeki sÃ¼rÃ¼mden bu siteyi Ã¼retir

Site arama motorlarÄ±nda listelenmez (`noindex`); yalnÄ±zca baÄŸlantÄ±yÄ± bilenler aÃ§ar.
