/* RoamIcons • MIT • Generated from the Swift artwork. See Tools/roam.template.js. */
(function RoamLibrary(root) {
  "use strict";
  const vectors = /* CATALOG */[];
  const entries = new Map(vectors.map(icon => [icon.id, icon]));
  const icons = Object.freeze(vectors.map(({id, title, category, duration}) =>
    Object.freeze({id, title, category, duration})));
  const live = new WeakMap();
  const reducedMotion = root.matchMedia?.("(prefers-reduced-motion: reduce)");
  let serial = 0;
  const at = (value, index) => Array.isArray(value) ? value[index] : value;
  const round = x => Math.round(x * 1000) / 1000;
  const escape = value => String(value).replace(/&/g, "&amp;").replace(/</g, "&lt;")
    .replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  const props = { d: "d", "stroke-width": "w", "stroke-opacity": "a", "fill-opacity": "fill" };

  function iconFor(name) {
    const icon = entries.get(name);
    if (!icon) throw new RangeError("Unknown Roam icon " + String(name));
    return icon;
  }
  function value(part, key, frame) {
    if (key === "fill") return round(at(part.f, frame) * at(part.a, frame));
    return at(part[key], frame);
  }
  function canChange(part, key) {
    return key === "fill" ? Array.isArray(part.f) || (part.f > 0 && Array.isArray(part.a))
      : Array.isArray(part[key]);
  }
  function makePath(icon, part, reference, animated) {
    let attrs = "", motion = "";
    const color = part.cut ? "black" : "currentColor";
    for (const [attr, key] of Object.entries(props)) {
      if ((key === "a" || key === "w") && !part.w) continue;
      if (key === "fill" && !part.f) continue;
      const initial = value(part, key, 0);
      if (initial !== 1 || key === "w") attrs += ' ' + attr + '="' + initial + '"';
      if (animated && canChange(part, key)) {
        const seq = Array.from({length: icon.steps + 1}, (_, i) => value(part, key, i));
        motion += '<animate attributeName="' + attr + '" begin="' + reference + '.click" dur="' +
          icon.duration + 'ms" calcMode="discrete" restart="always" fill="remove" values="' +
          seq.join(";") + '"/>';
      }
    }
    attrs += ' fill="' + (part.f ? color : "none") + '" stroke="' + (part.w ? color : "none") + '"';
    return '<path' + attrs + (motion ? '>' + motion + '</path>' : '/>');
  }

  /// Returns an SVG string. Use a unique instance when inserting multiple copies of an animated icon.
  function svg(name, options = {}) {
    const icon = iconFor(name);
    const animated = options.animated === true;
    // A dash in a SMIL event reference is parsed as an offset in some engines.
    const suffix = options.instance == null ? "" : "_" + Array.from(String(options.instance),
      ch => /[a-zA-Z0-9]/.test(ch) ? ch : "_" + ch.codePointAt(0).toString(16) + "_").join("");
    const id = "roam_" + icon.id + suffix;
    const size = options.size ?? 24;
    if (!(Number.isFinite(size) && size > 0 && size <= 8192)) throw new RangeError("Invalid size");
    const color = options.color || "currentColor";
    if (!/^(?:currentColor|#[\da-f]{3}|#[\da-f]{6})$/i.test(color)) throw new RangeError("Invalid color");
    const title = escape(options.label || icon.title);
    const tag = animated ? ' id="' + id + '"' : "";
    const label = options.decorative ? ' aria-hidden="true"' : ' role="img" aria-label="' + title + '"';
    const ink = color === "currentColor" ? "" : ' color="' + color + '"';
    let xml = '<svg xmlns="http://www.w3.org/2000/svg" width="' + size + '" height="' + size +
      '" viewBox="0 0 24 24" stroke-linecap="round" stroke-linejoin="round" fill="none"' + tag + label + ink + '>';
    if (!options.decorative) xml += "<title>" + title + "</title>";
    let mask = "";
    const negatives = icon.parts.filter(part => part.cut);
    if (negatives.length) {
      mask = ' mask="url(#' + id + '-cut)"';
      xml += '<defs><mask id="' + id + '-cut" maskUnits="userSpaceOnUse" x="0" y="0" width="24" height="24">' +
        '<rect width="24" height="24" fill="white"/>' +
        negatives.map(part => makePath(icon, part, id, false)).join("") + '</mask></defs>';
    }
    const transform = icon.scale < 1 ? ' transform="translate(12 12) scale(' + icon.scale + ') translate(-12 -12)"' : "";
    function parts(run) {
      return icon.parts.filter(part => !part.cut).map(part => makePath(icon, part, id, run)).join("");
    }
    if (animated) {
      xml += '<style>#' + id + ' .roam-still{display:none}@media(prefers-reduced-motion:reduce){#' +
        id + ' .roam-still{display:inline}#' + id + ' .roam-motion{display:none}}</style>' +
        '<rect width="24" height="24" fill="transparent" pointer-events="all"/>';
    }
    xml += "<g" + transform + mask + ">";
    xml += animated ? '<g class="roam-motion">' + parts(true) + '</g><g class="roam-still">' + parts(false) + '</g>' : parts(false);
    return xml + "</g></svg>";
  }

  function paint(state, index) {
    if (state.index === index) return;
    state.index = index;
    for (const {node, part, updates} of state.layers) {
      for (const [attr, key] of updates) node.setAttribute(attr, value(part, key, index));
    }
  }
  function stop(element) {
    const state = live.get(element);
    if (!state) return;
    if (state.frame) cancelAnimationFrame(state.frame);
    state.frame = 0;
    paint(state, 0);
  }

  /// Mounts into a caller-owned span, button or other empty container.
  function mount(element, name, options = {}) {
    const icon = iconFor(name);
    stop(element);
    element.innerHTML = svg(name, { ...options, animated: false, instance: ++serial });
    const paths = element.querySelectorAll("svg > g > path");
    const layers = icon.parts.filter(part => !part.cut).map((part, i) => ({
      part, node: paths[i],
      updates: Object.entries(props).filter(([, key]) => canChange(part, key))
    }));
    live.set(element, {icon, layers, frame: 0, index: 0});
    return element;
  }

  /// Only active icons schedule frames. Repeated activations restart the same timeline.
  function play(element) {
    const state = live.get(element);
    if (!state) throw new Error("Mount a Roam icon before playing it");
    stop(element);
    if (reducedMotion?.matches) return;
    const start = performance.now();
    function tick(now) {
      const t = Math.max(0, (now - start) / state.icon.duration);
      if (t >= 1 || !element.isConnected || live.get(element) !== state || reducedMotion?.matches) {
        paint(state, 0);
        state.frame = 0;
        return;
      }
      paint(state, Math.round(t * state.icon.steps));
      state.frame = requestAnimationFrame(tick);
    }
    state.frame = requestAnimationFrame(tick);
  }

  // The offline gallery can export its own copy of this player without a fetch.
  function source() {
    return "/* RoamIcons • MIT • Generated from the Swift artwork. See Tools/roam.template.js. */\n(" +
      RoamLibrary.toString() + ")(globalThis);\n";
  }
  const api = Object.freeze({ icons, svg, mount, play, stop, source });
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.RoamIcons = api;
})(globalThis);
