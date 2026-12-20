const FRAME_W = 2160;
const FRAME_H = 3840;

export function initScale(stageEl) {
  function fit() {
    const scale = Math.min(window.innerWidth / FRAME_W, window.innerHeight / FRAME_H);
    stageEl.style.transform = "scale(" + scale + ")";
  }
  window.addEventListener("resize", fit);
  fit();
}
