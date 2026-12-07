// Ruhsat Yolu · uye-yonet
// Yöneticinin uygulama içinden kullanıcı eklemesini ve şifre yenilemesini sağlar.
// Yalnızca "uyeler" tablosunda yönetici olarak işaretli, giriş yapmış kişiler çağırabilir.
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const yanit = (govde: unknown, durum = 200) =>
  new Response(JSON.stringify(govde), { status: durum, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return yanit({ hata: "Yalnızca POST." }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const kullanici = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
      auth: { persistSession: false },
    });
    const { data: yonetici, error: yErr } = await kullanici.rpc("yonetici_mi");
    if (yErr || yonetici !== true) return yanit({ hata: "Bu işlem için yönetici olmanız gerekir." }, 403);

    const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, { auth: { persistSession: false } });
    const b = await req.json().catch(() => ({}));
    const email = String(b.email ?? "").trim().toLowerCase();
    const sifre = String(b.sifre ?? "");
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email) || email.length > 254) return yanit({ hata: "E-posta adresi geçersiz." }, 400);
    if (sifre.length < 8 || sifre.length > 72) return yanit({ hata: "Şifre en az 8 karakter olmalı." }, 400);

    const kimlikBul = async (): Promise<string | null> => {
      for (let page = 1; page <= 20; page++) {
        const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 200 });
        if (error) throw error;
        const u = data.users.find((x) => (x.email ?? "").toLowerCase() === email);
        if (u) return u.id;
        if (data.users.length < 200) return null;
      }
      return null;
    };

    if (b.islem === "ekle") {
      const ad = String(b.ad ?? "").trim().slice(0, 60);
      if (!ad) return yanit({ hata: "Ad soyad gerekli." }, 400);
      const gorev = b.gorev ? String(b.gorev).trim().slice(0, 60) : null;
      let vardi = false;
      const { error: cErr } = await admin.auth.admin.createUser({ email, password: sifre, email_confirm: true });
      if (cErr) {
        const id = await kimlikBul();
        if (!id) return yanit({ hata: "Kullanıcı oluşturulamadı: " + cErr.message }, 400);
        const { error: uErr } = await admin.auth.admin.updateUserById(id, { password: sifre, email_confirm: true });
        if (uErr) return yanit({ hata: "Şifre ayarlanamadı: " + uErr.message }, 400);
        vardi = true;
      }
      const { error: iErr } = await admin.from("uyeler").upsert({ email, ad, gorev, yonetici: !!b.yonetici, aktif: true });
      if (iErr) return yanit({ hata: "Listeye eklenemedi: " + iErr.message }, 400);
      return yanit({ tamam: true, vardi });
    }

    if (b.islem === "sifre") {
      const { data: uye } = await admin.from("uyeler").select("email").eq("email", email).maybeSingle();
      if (!uye) return yanit({ hata: "Bu e-posta kullanıcı listesinde yok." }, 404);
      const id = await kimlikBul();
      if (!id) return yanit({ hata: "Bu e-postayla giriş hesabı bulunamadı. Kullanıcıyı yeniden ekleyin." }, 404);
      const { error } = await admin.auth.admin.updateUserById(id, { password: sifre });
      if (error) return yanit({ hata: "Şifre değiştirilemedi: " + error.message }, 400);
      return yanit({ tamam: true });
    }

    return yanit({ hata: "Bilinmeyen işlem." }, 400);
  } catch (e) {
    return yanit({ hata: "Sunucu hatası: " + (e instanceof Error ? e.message : String(e)) }, 500);
  }
});
