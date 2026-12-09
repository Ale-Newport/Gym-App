// Progressive enhancement only: every page works without this file.
(() => {
  const reduce = matchMedia("(prefers-reduced-motion: reduce)");

  // The week rail: light today's day on load, then the day being read.
  const links = [...document.querySelectorAll(".week a")];
  if (links.length) {
    const byId = new Map(links.map((a) => [a.hash.slice(1), a]));
    const mark = (link) => links.forEach((a) => a.setAttribute("aria-current", String(a === link)));
    const today = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"][new Date().getDay()];
    mark(byId.get(today));
    const seen = new Map();
    const observer = new IntersectionObserver(
      (entries) => {
        for (const e of entries) seen.set(e.target.id, e.isIntersecting ? e.intersectionRatio : 0);
        const best = [...seen].sort((a, b) => b[1] - a[1])[0];
        if (best && best[1] > 0) mark(byId.get(best[0]));
      },
      { rootMargin: "-35% 0px -45% 0px", threshold: [0, 0.25, 0.5, 1] },
    );
    for (const id of byId.keys()) {
      const section = document.getElementById(id);
      if (section) observer.observe(section);
    }
  }

  // The hero's rest timer counts the same 90 seconds its ring draws. Frozen at 1:30 under reduced motion.
  const timer = document.querySelector("[data-rest]");
  const rest = timer?.querySelector(".rest-time");
  if (rest && !reduce.matches) {
    const run = () => {
      const total = 90;
      const start = performance.now();
      const tick = () => {
        const left = total - (Math.floor((performance.now() - start) / 1000) % total);
        rest.textContent = `${Math.floor(left / 60)}:${String(left % 60).padStart(2, "0")}`;
      };
      timer.classList.add("is-running");
      tick();
      setInterval(tick, 1000);
    };
    // Start once the page has loaded and settled: the countdown is a detail, not the first paint.
    const later = () => setTimeout(run, 1200);
    document.readyState === "complete" ? later() : addEventListener("load", later, { once: true });
  }

  // The demo loads only once it scrolls into view, then plays muted while visible. Without
  // JavaScript, or under reduced motion, it keeps its native controls and waits to be played.
  for (const video of document.querySelectorAll("video[data-autoplay]")) {
    if (reduce.matches) continue;
    video.removeAttribute("controls");
    new IntersectionObserver(([e]) => (e.isIntersecting ? video.play().catch(() => {}) : video.pause())).observe(video);
  }
})();
