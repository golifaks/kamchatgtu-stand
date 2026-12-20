async function fetchText(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error("Не удалось загрузить " + url);
  return res.text();
}

export async function loadScreens(screenNames) {
  const root = document.getElementById("screens-root");
  for (const name of screenNames) {
    const html = await fetchText("screens/" + name + ".html");
    root.insertAdjacentHTML("beforeend", html);
  }
}

export async function loadComponents() {
  const nodes = Array.from(document.querySelectorAll("[data-component]"));
  await Promise.all(
    nodes.map(async (node) => {
      const name = node.dataset.component;
      const html = await fetchText("components/" + name + ".html");
      node.outerHTML = html;
    })
  );
}

export async function loadModal() {
  const root = document.getElementById("modal-root");
  root.innerHTML = await fetchText("components/modal.html");
}
