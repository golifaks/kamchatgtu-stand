import { loadScreens, loadComponents, loadModal } from "./core/loader.js";
import { initScale } from "./core/scale.js";
import { initTheme } from "./core/theme.js";
import { initModal } from "./components/modal.js";
import { initRouter } from "./core/router.js";
import { BUTTONS_MAP } from "./config/buttons-map.js";

function renderSectionButtons() {
  document.querySelectorAll("[data-buttons]").forEach((container) => {
    const key = container.dataset.buttons;
    const list = BUTTONS_MAP[key] || [];

    container.innerHTML = list
      .map(
        (item) =>
          '<button class="pill" type="button" data-info="' +
          item.info +
          '" data-desc="' +
          item.desc +
          '" data-url="' +
          item.url +
          '">' +
          item.label +
          "</button>"
      )
      .join("");
  });
}

async function bootstrap() {
  const stage = document.getElementById("stage");

  await loadScreens(["home", "applicants", "students", "about"]);
  await loadComponents();
  await loadModal();

  renderSectionButtons();
  initScale(stage);
  initTheme();

  const modal = initModal();
  initRouter(modal);
}

bootstrap().catch((err) => {
  console.error("Ошибка инициализации стенда:", err);
});
