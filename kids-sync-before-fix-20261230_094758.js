(async function () {
  "use strict";

  const TABLE = "website_submissions";
  let timer = null;
  let running = false;

  async function clientReady() {
    for (let i = 0; i < 100; i++) {
      const client = window.db || window.KidsSupabaseClient;
      if (client && typeof client.from === "function") return client;
      await new Promise(r => setTimeout(r, 300));
    }
    throw new Error("Supabase connection not ready");
  }

  function readProfiles() {
    const map = new Map();

    for (const key of ["kidsProfiles", "kidsWorldProfiles"]) {
      try {
        const raw = localStorage.getItem(key);
        if (!raw) continue;
        const parsed = JSON.parse(raw);
        const list = Array.isArray(parsed)
          ? parsed
          : (parsed && Array.isArray(parsed.profiles)
              ? parsed.profiles
              : (parsed && typeof parsed === "object"
                  ? Object.values(parsed) : []));

        for (const p of list) {
          if (p && p.id != null) {
            map.set(String(p.id), {
              ...p,
              id: String(p.id)
            });
          }
        }
      } catch (e) {}
    }
    return [...map.values()];
  }

  async function syncProfiles() {
    if (running) return;
    running = true;

    try {
      const client = await clientReady();
      const profiles = readProfiles();

      if (!profiles.length) return;

      const rows = profiles.map(p => ({
        page_name: "Kids Profile",
        form_name: "Kids Profile",
        user_name: p.name || "Unknown",
        user_email: null,
        form_data: {
          ...p,
          profile_id: String(p.id),
          record_type: "kids_profile"
        },
        source_url: location.href
      }));

      const { error } = await client
        .from(TABLE)
        .upsert(rows, { onConflict: "profile_id" });

      if (error) throw error;

      console.info("Kids profiles synced:", rows.length);
    } catch (e) {
      console.error("Kids profile sync error:", e.message);
    } finally {
      running = false;
    }
  }

  function schedule() {
    clearTimeout(timer);
    timer = setTimeout(syncProfiles, 800);
  }

  const original = Storage.prototype.setItem;
  Storage.prototype.setItem = function (key, value) {
    const result = original.call(this, key, value);
    if (this === localStorage &&
        ["kidsProfiles", "kidsWorldProfiles"].includes(key)) {
      schedule();
    }
    return result;
  };

  window.addEventListener("kids-profile-saved", schedule);
  window.addEventListener("load", schedule);
  schedule();
})();
