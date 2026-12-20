export function initRouter(modal) {
  function showScreen(name) {
    document.querySelectorAll(".screen").forEach((screen) => {
      screen.classList.toggle("is-active", screen.dataset.screen === name);
    });
  }

  document.addEventListener("click", (e) => {
    const btn = e.target.closest("[data-goto]");
    if (!btn) return;

    const target = btn.dataset.goto;
    const activeScreen = document.querySelector(".screen.is-active");

    if (target === "home" && activeScreen && activeScreen.dataset.screen === "home") {
      modal.open({
        title: "КамчатГТУ — контакты",
        desc: "г. Петропавловск-Камчатский, ул. Ключевская, 35. Приёмная ректора: (4152) 300-933. E-mail: kamchatgtu@kamchatgtu.ru",
        url: "https://kamchatgtu.ru/"
      });
      return;
    }

    showScreen(target);
  });
}
