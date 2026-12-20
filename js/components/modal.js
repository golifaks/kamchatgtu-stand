export function initModal() {
  const modal = document.getElementById("infoModal");
  const titleEl = document.getElementById("modalTitle");
  const descEl = document.getElementById("modalDesc");
  const urlEl = document.getElementById("modalUrl");
  const qrEl = document.getElementById("modalQr");
  const linkEl = document.getElementById("modalLink");

  function open({ title, desc, url }) {
    titleEl.textContent = title;
    descEl.textContent = desc;
    urlEl.textContent = url;
    linkEl.href = url;
    qrEl.src = "https://api.qrserver.com/v1/create-qr-code/?size=360x360&data=" + encodeURIComponent(url);
    modal.classList.add("is-open");
    modal.setAttribute("aria-hidden", "false");
  }

  function close() {
    modal.classList.remove("is-open");
    modal.setAttribute("aria-hidden", "true");
  }

  document.addEventListener("click", (e) => {
    const infoBtn = e.target.closest("[data-info]");
    if (infoBtn) {
      open({
        title: infoBtn.dataset.info,
        desc: infoBtn.dataset.desc,
        url: infoBtn.dataset.url
      });
      return;
    }

    if (e.target.closest("[data-close-modal]")) {
      close();
    }
  });

  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") close();
  });

  return { open, close };
}
