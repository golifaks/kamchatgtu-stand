const FRAME_W = 2160;
const FRAME_H = 3840;

export function initScale(stageEl) {
  let raf = 0;

  function fit() {
    cancelAnimationFrame(raf);
    raf = requestAnimationFrame(() => {
      const vw = window.innerWidth;
      const vh = window.innerHeight;
      const scale = Math.min(vw / FRAME_W, vh / FRAME_H);
      stageEl.style.transform =
        "translate(-50%, -50%) scale(" + scale + ")";
    });
  }

  window.addEventListener("resize", fit);
  window.addEventListener("orientationchange", fit);

  if (window.visualViewport) {
    window.visualViewport.addEventListener("resize", fit);
    window.visualViewport.addEventListener("scroll", fit);
  }

  // Реакция на смену масштаба ОС/браузера — без вечного цикла
  function watchResolution() {
    fit();
  }
  window.addEventListener("load", watchResolution);
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden) fit();
  });

  if (document.fonts && document.fonts.ready) {
    document.fonts.ready.then(fit);
  }

  fit();
}
