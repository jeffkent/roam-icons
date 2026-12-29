(function () {
  "use strict";
  const $ = s => document.querySelector(s);
  const $$ = s => Array.from(document.querySelectorAll(s));
  const root = document.documentElement;
  const icons = RoamIcons.icons;
  const meta = new Map(icons.map(icon => [icon.id, icon]));
  const phone = matchMedia("(max-width: 900px)");
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  const systemDark = matchMedia("(prefers-color-scheme: dark)");
  const aliases = {
    discover: "navigation explore direction needle", passport: "travel visa stamp", search: "find magnifier",
    add: "plus new create", close: "cross x dismiss cancel clear", checkmark: "tick done success yes",
    edit: "pen pencil write", trash: "bin delete remove", bookmark: "save reading", heart: "like love favourite favorite",
    recenter: "gps locate location arrow", pin: "location marker poi", moon: "dark night", sun: "bright light day",
    palette: "paint theme color colour", layers: "stack collection", adjustments: "sliders settings controls preferences",
    camera: "take photo picture shoot", photo: "image gallery landscape picture", airplane: "plane flight fly airport aeroplane",
    bicycle: "bike cycle", car: "automobile drive", ferry: "ship boat", train: "rail railway", subway: "metro underground",
    smartphone: "mobile phone", mail: "email envelope message", bell: "notification alerts", phoneCall: "telephone dial",
    person: "user profile account", group: "team users friends", chat: "conversation comment speech bubble message",
    coffee: "cafe café espresso cup", restaurant: "dining knife fork", hotel: "building stay lodging", home: "house",
    mountains: "mountain peak hiking", lock: "padlock privacy security", wifi: "internet connection wireless network",
    creditCard: "payment bank", cash: "money bills", refresh: "reload sync repeat", volume: "speaker sound audio",
    musicNote: "music song audio", record: "capture", suitcase: "luggage baggage", alarm: "wake clock"
  };
  const searchable = text => text.normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase().replace(/[^a-z0-9]/g,"");
  const index = new Map(icons.map(icon => [icon.id,
    [icon.id, icon.title, icon.category, ...(aliases[icon.id] || "").split(" ")].map(searchable)]));
  function read(key, fallback) {
    try { return JSON.parse(localStorage.getItem("roam." + key)) ?? fallback; }
    catch { return fallback; }
  }
  function remember(key, value) {
    try { localStorage.setItem("roam." + key, JSON.stringify(value)); return true; }
    catch { return false; }
  }

  const stored = read("saved", []);
  const favorites = new Set(Array.isArray(stored) ? stored.filter(id => meta.has(id)) : []);
  let selected = "map", group = "All icons", format = "SwiftUI", picked = 1;
  let dark = read("theme", null);
  if (typeof dark !== "boolean") dark = null;
  let lastToast, ripple = [];
  const grid = $("#grid"), search = $("#search");
  const cells = new Map();
  const groups = { "All icons":"layers", Saved:"heart", Essentials:"map", Actions:"adjustments",
    Food:"coffee", Media:"play", Navigation:"discover", Outdoors:"mountains", People:"person",
    Places:"home", Transit:"train", Travel:"suitcase", Weather:"partlyCloudy" };
  const colors = [
    ["Ink","#191c29","#f1f4fc"], ["Blue","#3454e8","#94afff"], ["Teal","#008374","#55d2bb"],
    ["Coral","#cf4359","#ff8e9d"], ["Violet","#8141ca","#c9a0ff"]
  ];
  const hex = () => colors[picked][root.dataset.theme === "dark" ? 2 : 1];
  const art = (element, id) => RoamIcons.mount(element, id, {decorative: true});
  const make = (tag, text) => {
    const element = document.createElement(tag);
    if (text !== undefined) element.textContent = text;
    return element;
  };
  function say(text) {
    clearTimeout(lastToast);
    const toast = $("#notice");
    ($$("dialog[open]").at(-1) || document.body).append(toast);
    toast.textContent = text;
    toast.hidden = false;
    lastToast = setTimeout(() => { toast.hidden = true; }, 1900);
  }
  function play(...nodes) {
    if (reduced.matches) return;
    for (const node of nodes) if (node?.isConnected) RoamIcons.play(node);
  }
  function replay() {
    if (reduced.matches) { say("Reduce Motion is on"); return; }
    play($("#big-icon i"), $("#quick i"), cells.get(selected)?.firstChild, $("#replay i"));
  }
  function stopWave() {
    for (const timer of ripple) clearTimeout(timer);
    ripple = [];
  }
  function playAll() {
    if (reduced.matches) { say("Reduce Motion is on"); return; }
    stopWave();
    const top = phone.matches ? $("#categories").getBoundingClientRect().bottom : $(".topbar").getBoundingClientRect().bottom;
    const bottom = !$("#mobile-bar").hidden && phone.matches ? $("#mobile-bar").getBoundingClientRect().top : innerHeight;
    const visible = Array.from(grid.children).filter(tile => {
      const box = tile.getBoundingClientRect();
      return box.bottom > top && box.top < bottom;
    });
    play($("#play-all i"), $("#big-icon i"), $("#quick i"));
    visible.forEach((tile, i) => {
      ripple.push(setTimeout(() => play(tile.firstChild), Math.min(28, 440 / visible.length) * i));
    });
  }
  function sample() {
    const size = Number($("#size").value);
    const color = hex();
    const rgb = [1, 3, 5].map(i => (parseInt(color.slice(i, i + 2), 16) / 255).toFixed(4));
    let code;
    if (format === "SwiftUI") {
      code = 'RoamIconButton(.' + selected + ', label: "' + meta.get(selected).title + '", size: ' + size + ') { }\n' +
        '.foregroundStyle(Color(red: ' + rgb[0] + ', green: ' + rgb[1] + ', blue: ' + rgb[2] + '))';
    } else if (format === "SVG") {
      code = RoamIcons.svg(selected, {animated: true, size, color, instance: "preview"});
    } else {
      code = '<button type="button" aria-label="' + meta.get(selected).title + '" style="min-height:44px;min-width:44px">\n' +
        '  <span id="glyph"></span>\n</button>\n<script src="roam-icons.js"></script>\n<script>\n' +
        '  const glyph = RoamIcons.mount(document.getElementById("glyph"), "' + selected + '",\n' +
        '    { size: ' + size + ', color: "' + color + '", decorative: true });\n' +
        '  glyph.parentElement.addEventListener("click", () => RoamIcons.play(glyph));\n</script>';
    }
    $("#snippet").textContent = code;
    $("#snippet").parentElement.scrollTop = 0;
    for (const button of $$("[data-format]")) button.setAttribute("aria-pressed", String(button.dataset.format === format));
  }
  function paintColors() {
    root.style.setProperty("--art", hex());
    $$("#colors button").forEach((button, i) => {
      button.style.setProperty("--swatch", colors[i][root.dataset.theme === "dark" ? 2 : 1]);
      button.setAttribute("aria-pressed", String(picked === i));
    });
    sample();
  }
  function updateTheme() {
    const night = dark ?? systemDark.matches;
    root.dataset.theme = night ? "dark" : "light";
    $("#theme").setAttribute("aria-label", night ? "Use light theme" : "Use dark theme");
    art($("#theme i"), night ? "sun" : "moon");
    paintColors();
  }
  function syncSaved() {
    const saved = favorites.has(selected);
    for (const button of [$("#favorite"), $("#quick-save")]) {
      button.setAttribute("aria-pressed", String(saved));
      button.setAttribute("aria-label", "Save " + meta.get(selected).title);
      button.title = saved ? "Remove from saved" : "Save icon";
    }
    cells.get(selected)?.classList.toggle("saved", saved);
    $("[data-group='Saved'] small").textContent = favorites.size;
    $("#pack-saved").disabled = !favorites.size;
    $("#pack-caption").textContent = favorites.size ? favorites.size + " animated SVG" + (favorites.size === 1 ? "" : "s") :
      "Save an icon with the heart to start";
  }
  function toggleSaved() {
    const wasSaved = favorites.has(selected);
    if (wasSaved) favorites.delete(selected);
    else favorites.add(selected);
    syncSaved();
    play($("#favorite i"), $("#quick-save i"));
    const kept = remember("saved", Array.from(favorites));
    say((wasSaved ? "Removed from saved" : "Icon saved") + (kept ? "" : " for this session"));
    if (group === "Saved") filter(false);
  }
  function select(id, activate = true) {
    cells.get(selected)?.setAttribute("aria-pressed", "false");
    selected = id;
    const icon = meta.get(id);
    const tile = cells.get(id);
    tile.setAttribute("aria-pressed", "true");
    $("#name").textContent = $("#mini-name").textContent = icon.title;
    $("#category").textContent = $("#mini-category").textContent = icon.category;
    $("#time").textContent = icon.duration + " ms";
    $("#big-icon").setAttribute("aria-label", "Replay " + icon.title);
    $("#quick").setAttribute("aria-label", "Play " + icon.title);
    art($("#big-icon i"), id);
    art($("#quick i"), id);
    syncSaved();
    sample();
    if (activate) {
      if (phone.matches) $("#mobile-bar").hidden = false;
      play(tile.firstChild, $("#big-icon i"), $("#quick i"));
    }
  }
  function filter(resetScroll = true) {
    stopWave();
    const query = search.value.trim();
    const words = query.split(/\s+/).map(searchable);
    const rows = icons.filter(icon => {
      const included = group === "All icons" || (group === "Saved" ? favorites.has(icon.id) : group === icon.category);
      return included && (!query || words.every(word => word && index.get(icon.id).some(part => part.includes(word))));
    });
    const fragment = document.createDocumentFragment();
    for (const icon of rows) fragment.append(cells.get(icon.id));
    grid.replaceChildren(fragment);
    $("#heading").textContent = query && group === "All icons" ? "Results" : group;
    $("#count").textContent = rows.length;
    $("#count").setAttribute("aria-label", rows.length + (rows.length === 1 ? " icon" : " icons"));
    $("#play-all").disabled = !rows.length;
    $("#desktop").hidden = !rows.length;
    $("#clear").hidden = !search.value;
    $("#shortcut").hidden = !!search.value;
    $("#empty").hidden = !!rows.length;
    const noSaved = group === "Saved" && !favorites.size;
    $("#empty-title").textContent = noSaved ? "No saved icons yet" : "No icons found";
    $("#empty-body").textContent = noSaved ? "Select a drawing and tap the heart to save it here." :
      "Try a different name or search all collections.";
    if (resetScroll) {
      window.scrollTo(0, 0);
      $("#mobile-bar").hidden = true;
    }
    if (!cells.get(selected).isConnected && !$("#inspector").open) {
      $("#mobile-bar").hidden = true;
      if (rows.length) select(rows[0].id, false);
    }
    for (const button of $$("#categories button")) button.setAttribute("aria-pressed", String(button.dataset.group === group));
  }
  function openGroup(name) {
    group = name;
    search.value = "";
    filter();
    const button = $$("#categories button").find(b => b.dataset.group === name);
    if (phone.matches) button.scrollIntoView({block: "nearest", inline: "nearest"});
    play(button.firstChild);
  }
  function download(blob, filename) {
    const link = make("a");
    link.href = URL.createObjectURL(blob);
    link.download = filename;
    document.body.append(link);
    link.click();
    link.remove();
    setTimeout(() => URL.revokeObjectURL(link.href), 30000);
  }
  async function copy() {
    const snippet = $("#snippet");
    let ok = false;
    try { await navigator.clipboard.writeText(snippet.textContent); ok = true; }
    catch {
      const range = document.createRange();
      range.selectNodeContents(snippet);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      try { ok = document.execCommand("copy"); } catch { /* Keep the selection for manual copying. */ }
      if (ok) selection.removeAllRanges();
    }
    say(ok ? "Code copied" : "Code selected. Use Copy to finish.");
    play($("#copy i"));
  }

  // Construct the drawings once. Filtering reuses their DOM nodes and player state.
  for (const node of $$("[data-icon]")) art(node, node.dataset.icon);
  for (const {id, title} of icons) {
    const tile = make("button");
    tile.className = "cell";
    tile.dataset.id = id;
    tile.setAttribute("aria-pressed", "false");
    tile.classList.toggle("saved", favorites.has(id));
    tile.append(art(make("i"), id), make("span", title));
    tile.addEventListener("click", () => select(id));
    cells.set(id, tile);
  }
  for (const category of new Set(icons.map(i => i.category))) groups[category] ??= "layers";
  for (const [name, id] of Object.entries(groups)) {
    const list = $("#categories");
    if (name === "Essentials") {
      const label = make("div", "Collections");
      label.className = "section";
      list.append(label);
    }
    const button = make("button");
    button.dataset.group = name;
    const count = name === "All icons" ? icons.length : icons.filter(icon => icon.category === name).length;
    button.append(art(make("i"), id), make("span", name), make("small", count));
    button.addEventListener("click", () => openGroup(name));
    list.append(button);
  }
  colors.forEach(([name], i) => {
    const button = make("button");
    button.title = name;
    button.setAttribute("aria-label", name);
    button.addEventListener("click", () => { picked = i; paintColors(); replay(); });
    $("#colors").append(button);
  });
  $("#theme").addEventListener("click", () => {
    dark = root.dataset.theme !== "dark";
    remember("theme", dark);
    updateTheme();
    play($("#theme i"));
  });
  systemDark.addEventListener("change", () => { if (dark === null) updateTheme(); });
  reduced.addEventListener("change", () => {
    stopWave();
    if (reduced.matches) for (const node of $$("i")) RoamIcons.stop(node);
  });
  $("#size").addEventListener("input", event => {
    const size = event.target.value;
    root.style.setProperty("--size", size + "px");
    $("#pixels").textContent = size + " px";
    sample();
  });
  for (const b of $$("[data-format]")) b.addEventListener("click", () => { format = b.dataset.format; sample(); });
  $("#copy").addEventListener("click", copy);
  $("#download-one").addEventListener("click", () => {
    const body = RoamIcons.svg(selected, {animated: true, size: Number($("#size").value), color: hex()});
    download(new Blob([body, "\n"], {type:"image/svg+xml"}), selected + ".svg");
    play($("#download-one i"));
  });
  const packs = {swift:"SwiftUI", animated:"Animated-SVG", static:"Static-SVG", saved:"Saved", web:"Web"};
  for (const b of $$("[data-pack]")) b.addEventListener("click", () => {
    const kind = b.dataset.pack;
    download(RoamArchive.pack(kind, Array.from(favorites)), "RoamIcons-" + packs[kind] + ".zip");
    play(b.lastElementChild);
  });
  $("#get-pack").addEventListener("click", () => $("#downloads").showModal());
  $("#license-text").textContent = RoamSource.LICENSE.trim().split(/\n\n+/)
    .slice(1).map(paragraph => paragraph.replace(/\n/g, " ")).join("\n\n");
  for (const b of [$("#license"),$("#license-link")]) b.addEventListener("click", () => $("#terms").showModal());
  for (const dialog of $$("dialog")) {
    dialog.querySelector(".dismiss").addEventListener("click", () => dialog.close());
    dialog.addEventListener("click", e => {
      if (e.target !== dialog) return;
      const box = dialog.getBoundingClientRect();
      if (e.clientX < box.left || e.clientX > box.right || e.clientY < box.top || e.clientY > box.bottom) dialog.close();
    });
    dialog.addEventListener("close", () => {
      if (dialog.contains($("#notice"))) { $("#notice").hidden = true; document.body.append($("#notice")); }
      if (dialog.id === "inspector") {
        $("#desktop").append($("#details"));
        if (!cells.get(selected).isConnected) filter(false);
      }
    });
  }
  $("#inspect").addEventListener("click", () => {
    $("#mobile-slot").append($("#details"));
    $("#inspector").showModal();
    $("#inspector").scrollTop = 0;
    play($("#big-icon i"));
  });
  phone.addEventListener("change", () => {
    if (!phone.matches && $("#inspector").open) $("#inspector").close();
    $("#mobile-bar").hidden = true;
  });
  $("#mini-close").addEventListener("click", () => {
    $("#mobile-bar").hidden = true;
    if (cells.get(selected).isConnected) cells.get(selected).focus({preventScroll:true});
  });
  for (const b of [$("#favorite"),$("#quick-save")]) b.addEventListener("click", toggleSaved);
  for (const b of [$("#quick"),$("#big-icon"),$("#replay")]) b.addEventListener("click", replay);
  $("#play-all").addEventListener("click", playAll);
  $("#show-all").addEventListener("click", () => { openGroup("All icons"); search.focus(); });
  search.addEventListener("input", () => filter());
  $("#clear").addEventListener("click", () => { search.value = ""; filter(); search.focus(); });
  document.addEventListener("keydown", event => {
    if ($("dialog[open]") || event.isComposing) return;
    const key = event.key;
    if ((key === "/" && event.target !== search) || ((event.metaKey || event.ctrlKey) && key.toLowerCase() === "k")) {
      event.preventDefault();
      search.focus();
      search.select();
    } else if (key === "Escape" && search.value) {
      event.preventDefault();
      $("#clear").click();
    } else if (key === "Escape" && !$("#mobile-bar").hidden) {
      $("#mini-close").click();
    } else if (event.target === search && ["Enter", "ArrowDown"].includes(key) && grid.firstChild) {
      event.preventDefault();
      grid.firstChild.focus();
      if (key === "Enter") grid.firstChild.click();
    } else if (event.target.matches(".cell") && key.startsWith("Arrow")) {
      event.preventDefault();
      const columns = getComputedStyle(grid).gridTemplateColumns.split(" ").length;
      const offset = {ArrowLeft:-1, ArrowRight:1, ArrowDown:columns, ArrowUp:-columns}[key];
      const next = grid.children[Array.from(grid.children).indexOf(event.target) + offset];
      if (next) next.focus();
    }
  });
  filter();
  updateTheme();
  select(selected, false);
})();
