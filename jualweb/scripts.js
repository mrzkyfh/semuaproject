(() => {
  /* ===========================
     SAFE DOM READY
  ============================ */
  const onReady = (fn) => {
    if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", fn);
    } else {
      fn();
    }
  };

  onReady(() => {
    /* ===========================
       AOS INIT (AMAN)
    ============================ */
    if (window.AOS && typeof window.AOS.init === "function") {
      AOS.init({
        duration: 700,
        easing: "ease-out-quart",
        once: true,
        offset: 80,
      });
    }

    /* ===========================
       UPDATE TAHUN FOOTER
    ============================ */
    const yearEl = document.getElementById("year");
    if (yearEl) yearEl.textContent = new Date().getFullYear();

    /* ===========================
       WHATSAPP HELPER (GLOBAL)
    ============================ */
    window.openWhatsApp = function (initialMessage) {
      const phoneNumber = "6285162902443"; // 🔁 ganti jika perlu
      const text =
        initialMessage || "Halo, saya tertarik dengan jasa pembuatan website.";
      const url =
        "https://wa.me/" + phoneNumber + "?text=" + encodeURIComponent(text);

      window.open(url, "_blank", "noopener,noreferrer");
    };

    /* ===========================
       MOBILE NAV TOGGLE
    ============================ */
    (() => {
      const toggle = document.querySelector(".nav-toggle");
      const links = document.querySelector(".nav-links");
      if (!toggle || !links) return;

      const closeMenu = () => {
        links.classList.remove("is-open");
        toggle.setAttribute("aria-expanded", "false");
      };

      toggle.addEventListener("click", () => {
        const isOpen = links.classList.toggle("is-open");
        toggle.setAttribute("aria-expanded", String(isOpen));
      });

      // klik link -> tutup
      links.querySelectorAll("a").forEach((a) =>
        a.addEventListener("click", closeMenu)
      );

      // klik di luar -> tutup
      document.addEventListener("click", (e) => {
        if (!links.classList.contains("is-open")) return;
        if (!links.contains(e.target) && !toggle.contains(e.target)) {
          closeMenu();
        }
      });

      // ESC -> tutup
      document.addEventListener("keydown", (e) => {
        if (e.key === "Escape") closeMenu();
      });

      // resize ke desktop -> tutup
      window.addEventListener("resize", () => {
        if (window.innerWidth >= 900) closeMenu();
      });
    })();

    /* ===========================
       AUTO SLIDE PHOTO BANNER
    ============================ */
    (() => {
      const slides = Array.from(document.querySelectorAll(".banner-slide"));
      if (!slides.length) return;

      let index = slides.findIndex((s) => s.classList.contains("is-active"));
      if (index < 0) index = 0;

      const show = (i) => {
        slides.forEach((s) => s.classList.remove("is-active"));
        slides[i].classList.add("is-active");
      };

      show(index);

      const intervalMs = 4500; // ⏱️ 4.5 detik (smooth)
      let timer = null;

      const start = () => {
        if (timer) return;
        timer = setInterval(() => {
          index = (index + 1) % slides.length;
          show(index);
        }, intervalMs);
      };

      const stop = () => {
        if (!timer) return;
        clearInterval(timer);
        timer = null;
      };

      // pause saat tab tidak aktif
      document.addEventListener("visibilitychange", () => {
        document.hidden ? stop() : start();
      });

      start();
    })();

    /* ===========================
       FAQ ACCORDION (DETAILS)
    ============================ */
    (() => {
      const items = document.querySelectorAll(".faq-item");
      if (!items.length) return;

      items.forEach((item) => {
        item.addEventListener("toggle", () => {
          if (!item.open) return;
          items.forEach((other) => {
            if (other !== item) other.removeAttribute("open");
          });
        });
      });
    })();
        /* ===========================
       LOGO INTERACTIVE (PREMIUM)
    ============================ */
    (() => {
      const logo = document.querySelector(".nav .logo");
      if (!logo) return;

      // floating halus
      logo.classList.add("is-float");

      // matikan parallax di touch device
      const isTouch = window.matchMedia("(pointer: coarse)").matches;
      if (isTouch) return;

      const img = logo.querySelector(".logo-img") || logo.querySelector("img");
      if (!img) return;

      let raf = null;

      logo.addEventListener("mousemove", (e) => {
        const r = logo.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width - 0.5;
        const y = (e.clientY - r.top) / r.height - 0.5;

        if (raf) cancelAnimationFrame(raf);
        raf = requestAnimationFrame(() => {
          const rotY = (x * 10).toFixed(2);
          const rotX = (-y * 8).toFixed(2);

          // NOTE: ini override sementara saat mouse move (biar interaktif)
          img.style.transform = `translateY(-2px) scale(1.05) rotateX(${rotX}deg) rotateY(${rotY}deg)`;
        });
      });

      logo.addEventListener("mouseleave", () => {
        if (raf) cancelAnimationFrame(raf);
        img.style.transform = ""; // balik normal (CSS hover/floating jalan lagi)
      });
    })();

        /* ===========================
       INTERACTIVE BACKGROUND PARALLAX
    ============================ */
    (() => {
      const wrap = document.querySelector(".page-wrapper");
      if (!wrap) return;

      const isTouch = window.matchMedia("(pointer: coarse)").matches;
      if (isTouch) return;

      let raf = null;

      window.addEventListener("mousemove", (e) => {
        if (raf) cancelAnimationFrame(raf);
        raf = requestAnimationFrame(() => {
          const x = (e.clientX / window.innerWidth - 0.5) * 40; // range px
          const y = (e.clientY / window.innerHeight - 0.5) * 40;
          wrap.style.setProperty("--bgx", `${x}px`);
          wrap.style.setProperty("--bgy", `${y}px`);
        });
      }, { passive: true });
    })();

        /* ===========================
       SCROLL EFFECT: BG PARALLAX (LIGHT)
       - No HTML change
       - Smooth + performance friendly
    ============================ */
    (() => {
      const wrap = document.querySelector(".page-wrapper");
      if (!wrap) return;

      // hormati user yang reduce motion
      const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      if (reduce) return;

      let raf = null;

      const update = () => {
        raf = null;
        const y = window.scrollY || 0;

        // angka kecil biar halus (bisa kamu ubah)
        const g1 = (y * 0.08).toFixed(2);  // grid
        const g2 = (y * 0.04).toFixed(2);  // glow

        // pakai CSS variable -> dipakai di pseudo element
        wrap.style.setProperty("--scrollGrid", `${g1}px`);
        wrap.style.setProperty("--scrollGlow", `${g2}px`);
      };

      const onScroll = () => {
        if (raf) return;
        raf = requestAnimationFrame(update);
      };

      update();
      window.addEventListener("scroll", onScroll, { passive: true });
    })();
        /* ===========================
       LOGO INTERACTIVE (PREMIUM)
    ============================ */
    (() => {
      const logo = document.querySelector(".nav .logo");
      if (!logo) return;

      logo.classList.add("is-float");

      const isTouch = window.matchMedia("(pointer: coarse)").matches;
      if (isTouch) return;

      const img = logo.querySelector(".logo-img") || logo.querySelector("img");
      if (!img) return;

      let raf = null;

      logo.addEventListener("mousemove", (e) => {
        const r = logo.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width - 0.5;
        const y = (e.clientY - r.top) / r.height - 0.5;

        if (raf) cancelAnimationFrame(raf);
        raf = requestAnimationFrame(() => {
          const rotY = (x * 10).toFixed(2);
          const rotX = (-y * 8).toFixed(2);
          img.style.transform = `translateY(-2px) scale(1.05) rotateX(${rotX}deg) rotateY(${rotY}deg)`;
        });
      });

      logo.addEventListener("mouseleave", () => {
        if (raf) cancelAnimationFrame(raf);
        img.style.transform = "";
      });
    })();
    



  });
})();
