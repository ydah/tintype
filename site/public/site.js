const search = document.querySelector("#search");
const dialog = document.querySelector("dialog");
const input = dialog.querySelector("input");
const results = [...dialog.querySelectorAll("a")];

function filterResults() {
  const words = input.value.trim().toLowerCase().split(/\s+/);
  for (const link of results) {
    link.hidden = !words.every(word => link.dataset.terms.includes(word));
  }
  dialog.querySelector("p").hidden = results.some(link => !link.hidden);
}

function openSearch() {
  dialog.showModal();
  input.select();
}

search.hidden = false;
search.addEventListener("click", openSearch);
input.addEventListener("input", filterResults);
document.addEventListener("keydown", event => {
  if (dialog.open || event.target.matches("input, textarea, select")) return;
  if (event.key === "/" || (event.key === "k" && (event.metaKey || event.ctrlKey))) {
    event.preventDefault();
    openSearch();
  }
});
dialog.addEventListener("click", event => {
  if (event.target.closest("a")) dialog.close();
});
dialog.addEventListener("keydown", event => {
  if (event.key === "Enter" && event.target === input) {
    event.preventDefault();
    results.find(link => !link.hidden)?.click();
  }
  if (event.key === "ArrowDown" || event.key === "ArrowUp") {
    event.preventDefault();
    const items = [input, ...results.filter(link => !link.hidden)];
    const next = items.indexOf(event.target) + (event.key === "ArrowDown" ? 1 : -1);
    items.at(next % items.length).focus();
  }
});

const language = document.querySelector("#language");
const theme = document.querySelector("#theme");
const copy = document.querySelector("#copy");
const manual = document.querySelector("#manual-copy");
const url = new URL(location.href);
let reset;

function showExample() {
  const lang = language.value;
  const path = "./examples/" + lang + "-" + theme.value;
  for (const snippet of document.querySelectorAll("[data-lang]")) {
    snippet.hidden = snippet.dataset.lang !== lang;
    if (!snippet.hidden) {
      const file = document.querySelector("#file");
      file.textContent = snippet.dataset.file + " ↗";
      file.href = new URL(snippet.dataset.file, file.href);
      snippet.scrollLeft = 0;
    }
  }
  const image = document.querySelector("#image");
  image.src = path + ".svg";
  image.alt = language.selectedOptions[0].text + " in " + theme.selectedOptions[0].text;
  document.querySelector("#download").href = image.src;
  const colors = theme.selectedOptions[0].dataset.colors.split(" ");
  document.querySelector(".swatch").style.background =
    "linear-gradient(115deg," + colors[0] + " 35%," + colors[1] + " 35% 65%," + colors[2] + " 65%)";
  manual.hidden = true;
  clearTimeout(reset);
  const label = copy.querySelector("span");
  label.textContent = "Copy HTML";
  copy.hidden = false;
  copy.disabled = true;
  fetch(path + ".html").then(response => {
    if (!response.ok) throw new Error();
    return response.text();
  }).then(html => {
    if (image.getAttribute("src") !== path + ".svg") return;
    manual.querySelector("textarea").value = html;
    copy.disabled = false;
  }).catch(() => {
    if (image.getAttribute("src") === path + ".svg") label.textContent = "HTML unavailable";
  });
}

if (copy) {
  copy.addEventListener("click", async () => {
    const field = manual.querySelector("textarea");
    try {
      await navigator.clipboard.writeText(field.value);
      const label = copy.querySelector("span");
      label.textContent = "Copied!";
      clearTimeout(reset);
      reset = setTimeout(() => { label.textContent = "Copy HTML"; }, 1800);
    } catch {
      manual.hidden = false;
      field.select();
    }
  });
}

function update() {
  if (language) {
    showExample();
  } else {
    for (const example of document.querySelectorAll("[data-language]")) {
      const lang = example.dataset.language;
      example.href = "../?lang=" + lang + "&theme=" + theme.value + "#demo";
      example.querySelector("img").src = "../examples/" + lang + "-" + theme.value + ".svg";
    }
  }
}

if (theme) {
  for (const select of document.querySelectorAll(".picker select")) {
    const key = select === language ? "lang" : "theme";
    const choice = url.searchParams.get(key);
    if ([...select.options].some(option => option.value === choice)) select.value = choice;
    select.parentElement.hidden = false;
    select.addEventListener("change", () => {
      url.searchParams.set(key, select.value);
      history.replaceState(null, "", url);
      update();
    });
  }
  update();
}
