// Build one self-contained, offline page from the same files used by Preview/index.html.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../", import.meta.url));
const base = path.join(root, "Preview");
const read = file => fs.readFileSync(path.resolve(base, file), "utf8");
const page = read("index.html")
  .replace('<link rel="stylesheet" href="gallery.css">', () => "<style>\n" + read("gallery.css") + "</style>")
  .replace(/<script(?: id="player")? src="([^"]+)"><\/script>/g, (_, file) =>
    "<script>\n" + read(file).replace(/<\/script/gi, "<\\/script") + "</script>");
if (/<(?:script|link)\b[^>]+(?:src|href)=/i.test(page.split("</head>")[0])) throw new Error("Unexpected dependency");
fs.mkdirSync(path.join(root, "reports"), {recursive:true});
fs.writeFileSync(path.join(root, "reports/RoamIcons.html"), page);
console.log("Standalone gallery written to reports/RoamIcons.html");
