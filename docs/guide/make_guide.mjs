// Makes the parameter guide from the design, so it can be made again after any change.
//
//   npm install          (once: three and playwright-core)
//   npm run guide
//
// It writes:
//   docs/parameter_guide.pdf   the guide for print (A4 landscape)
//   docs/site/                 the same guide as a web page, for GitHub Pages
//   docs/img/guide/            the figures, in a light and a dark version
//
// The parameter tables come from silvia_cup_holder.scad: the Customizer groups, the
// values, and the comments. The text comes from README.md. The figures are line-art
// renders of meshes that OpenSCAD exports from docs/guide/views.scad.
//
// Needs OpenSCAD and Chromium. Set OPENSCAD or CHROMIUM if they are not on the PATH.
import { execFileSync } from "node:child_process";
import { createServer } from "node:http";
import { createReadStream, existsSync, mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, extname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { chromium } from "playwright-core";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "../..");
process.chdir(root);
const GUIDE = "docs/guide";
const BUILD = `${GUIDE}/build`;
const IMG = "docs/img/guide";
const SITE = "docs/site";
const OPENSCAD = process.env.OPENSCAD ?? "openscad";
const CHROMIUM = process.env.CHROMIUM ?? ["/usr/bin/chromium", "/usr/bin/chromium-browser", "/usr/bin/google-chrome"].find(existsSync);
const SCAD = "silvia_cup_holder.scad";

// ---------- read the design ----------

/** The parameters of the design, by Customizer group, with their comments. */
function readParameters() {
  const groups = [];
  let group = null;
  let pending = [];
  for (const line of readFileSync(SCAD, "utf8").split("\n")) {
    if (line.startsWith("// ---------- derived values")) break;
    const g = line.match(/^\/\* \[(.+)\] \*\/$/);
    if (g) {
      group = { name: g[1], params: [] };
      groups.push(group);
      pending = [];
      continue;
    }
    const c = line.match(/^\/\/\s?(.*)$/);
    if (c) {
      pending.push(c[1]);
      continue;
    }
    const p = line.match(/^([a-z_][a-z0-9_]*)\s*=\s*([^;]+);\s*(?:\/\/\s*(.*))?$/);
    if (p && group) {
      // A trailing [..] is a Customizer hint, not a description.
      const trailing = (p[3] ?? "").replace(/^\[.*\]$/, "").trim();
      const desc = [...pending, trailing].filter(Boolean).join(" ");
      group.params.push({ name: p[1], value: p[2].trim(), desc, unit: unitOf(p[1], desc, p[2]) });
    }
    if (!line.trim() || p) pending = [];
  }
  return groups.filter((g) => g.name !== "Output" && g.params.length);
}

function unitOf(name, desc, value) {
  if (!/^-?[\d.]+$/.test(value.trim())) return "";
  if (/angle|twist|overhang|degrees|_trim/.test(name + " " + desc)) return "°";
  if (/count/.test(name)) return "";
  return "mm";
}

/** The values the design prints with echo(), for example the size of the legs piece. */
function readComputed() {
  const out = `${BUILD}/values.echo`;
  execFileSync(OPENSCAD, ["-o", out, "-D", "show_holder=false", SCAD], { stdio: "pipe" });
  return readFileSync(out, "utf8")
    .split("\n")
    .map((l) => l.match(/^ECHO: "(.*): (.*)"$/))
    .filter(Boolean)
    .map((m) => ({ label: m[1], value: m[2] }));
}

/** A section of README.md, from its heading to the next heading of the same level. */
function readmeSection(title) {
  const md = readFileSync("README.md", "utf8");
  const start = md.indexOf(`## ${title}\n`);
  if (start < 0) throw new Error(`README.md has no "## ${title}" section.`);
  const rest = md.slice(start + title.length + 4);
  const end = rest.search(/\n## /);
  return (end < 0 ? rest : rest.slice(0, end)).trim();
}

const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const inline = (s) =>
  esc(s)
    .replace(/`([^`]+)`/g, "<code>$1</code>")
    .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
    .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, '<a href="$2">$1</a>');

/** Paragraphs, bullet lists, and tables of simple Markdown to HTML. */
function markdown(md) {
  const out = [];
  for (const block of md.split(/\n\s*\n/)) {
    const lines = block.trim().split("\n");
    if (lines[0].startsWith("|")) {
      const rows = lines.filter((l) => !/^\|[-| ]+\|$/.test(l)).map((l) => l.slice(1, -1).split("|").map((c) => c.trim()));
      const [head, ...body] = rows;
      out.push(`<table class="fix"><thead><tr>${head.map((h) => `<th>${inline(h)}</th>`).join("")}</tr></thead><tbody>${body
        .map((r) => `<tr>${r.map((c) => `<td>${inline(c)}</td>`).join("")}</tr>`)
        .join("")}</tbody></table>`);
    } else if (lines[0].startsWith("- ")) {
      const items = block.trim().split(/\n- /).map((i) => i.replace(/^- /, "").replace(/\n\s*/g, " "));
      out.push(`<ul>${items.map((i) => `<li>${inline(i)}</li>`).join("")}</ul>`);
    } else out.push(`<p>${inline(lines.join(" "))}</p>`);
  }
  return out.join("\n");
}

// ---------- meshes ----------

const MESHES = ["legs", "cup", "glass", "machine", "tray", "legs_cut", "cup_cut", "fit_legs", "fit_cup"];

function exportMeshes() {
  mkdirSync(`${BUILD}/mesh`, { recursive: true });
  for (const obj of MESHES) {
    process.stdout.write(`  ${obj}.stl\n`);
    execFileSync(OPENSCAD, ["--export-format", "binstl", "-o", `${BUILD}/mesh/${obj}.stl`, "-D", `obj="${obj}"`, `${GUIDE}/views.scad`], {
      stdio: "pipe",
    });
  }
}

// ---------- figures ----------

function figures(groupY) {
  const m = (name) => `/${BUILD}/mesh/${name}.stl`;
  const pivot = [0, groupY];
  const holder = [{ url: m("legs") }, { url: m("cup") }];
  return {
    hero: { camera: [0.9, -1.8, 1.1], parts: [...holder, { url: m("glass"), finish: "clear" }] },
    exploded: {
      camera: [0.9, -1.8, 1.2],
      parts: [
        { url: m("legs"), focus: true },
        { url: m("cup"), focus: true, pos: [0, 0, 45], turn: 40, pivot },
        { url: m("glass"), finish: "clear", pos: [0, 0, 110] },
      ],
    },
    machine: {
      camera: [1.5, -1.3, 0.7],
      parts: [{ url: m("machine"), finish: "buy" }, { url: m("tray"), finish: "buy" }, { url: m("legs"), focus: true }, { url: m("cup"), focus: true }, { url: m("glass"), finish: "clear" }],
    },
    cup: { camera: [0.9, -1.8, 1.1], parts: [{ url: m("cup"), focus: true }, { url: m("glass"), finish: "clear", pos: [0, 0, 70] }] },
    fit: { camera: [1, -0.3, 0.35], parts: [{ url: m("legs_cut") }, { url: m("cup_cut"), focus: true }] },
    holder: { camera: [0.6, -1.4, 1.6], parts: [{ url: m("legs"), focus: true }, { url: m("cup"), pos: [0, 0, 40] }] },
    lock: {
      camera: [0.7, -1.2, 1.4],
      parts: [{ url: m("fit_legs"), focus: true }, { url: m("fit_cup"), focus: true, pos: [0, 0, 28], turn: 40, pivot }],
    },
    printing: {
      camera: [0.9, -1.8, 1.1],
      parts: [{ url: "/stl/silvia_cup_holder_legs.stl", focus: true }, { url: "/stl/silvia_cup_holder_cup.stl", focus: true, pos: [0, 95, 0] }],
    },
  };
}

/** Serves the repository folder, so the renderer can load three.js and the meshes. */
function serve() {
  const types = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".stl": "model/stl", ".css": "text/css", ".png": "image/png" };
  const server = createServer((req, res) => {
    const path = join(root, decodeURIComponent(new URL(req.url, "http://x").pathname));
    if (!path.startsWith(root) || !existsSync(path) || !statSync(path).isFile()) return res.writeHead(404).end();
    res.writeHead(200, { "Content-Type": types[extname(path)] ?? "application/octet-stream" });
    createReadStream(path).pipe(res);
  });
  return new Promise((ok) => server.listen(0, "127.0.0.1", () => ok(server)));
}

async function renderFigures(browser, base, specs) {
  mkdirSync(IMG, { recursive: true });
  const page = await browser.newPage();
  await page.goto(`${base}/${GUIDE}/render.html`);
  await page.waitForFunction(() => window.rendererReady === true);
  for (const [name, spec] of Object.entries(specs)) {
    for (const theme of ["light", "dark"]) {
      const url = await page.evaluate((s) => window.renderFigure(s), { ...spec, theme, width: 1600, height: 1100 });
      writeFileSync(`${IMG}/${name}-${theme}.png`, Buffer.from(url.split(",")[1], "base64"));
    }
    process.stdout.write(`  ${name}\n`);
  }
  await page.close();
}

// ---------- pages ----------

/** Which figure goes with which group of parameters. */
const GROUP_FIGURE = { Machine: "machine", Cup: "cup", Fit: "fit", Holder: "holder", "Twist lock": "lock", Printing: "printing" };
const GROUP_TEXT = {
  Machine: "Measure your machine. These values place the stand on the cup tray and set the height of the cup.",
  Cup: "Measure your cup. The cradle fits the base of the cup, and the cup height sets the gap under the spouts.",
  Fit: "These values set how tight each joint is. Change one value at a time, and check it with the fit-test pair.",
  Holder: "The shape of the two pieces. The section shows the cone seat, the flare, and the core inside the cup piece.",
  "Twist lock": "The lugs on the pedestal go down through the keyways in the hub lip. A 40° turn locks them, and the spring arms click into the groove.",
  Printing: "Both pieces print with no supports. The legs piece prints upside down, and the cup piece prints upright.",
};

/** One figure, with a light and a dark image. imgBase is the folder of the images, as the page sees it. */
const figure = (name, alt, imgBase) => `<figure class="fig">
  <img class="art-light" src="${imgBase}/${name}-light.png" alt="${esc(alt)}" />
  <img class="art-dark" src="${imgBase}/${name}-dark.png" alt="${esc(alt)}" />
</figure>`;

const paramTable = (g) => `<table class="params">
  <thead><tr><th>Parameter</th><th>Value</th><th>What it does</th></tr></thead>
  <tbody>${g.params
    .map((p) => `<tr><td><code>${p.name}</code></td><td class="num">${esc(p.value)}${p.unit && p.unit !== "°" ? " " : ""}${p.unit}</td><td>${inline(p.desc || "—")}</td></tr>`)
    .join("")}</tbody>
</table>`;

function pages(data, imgBase) {
  const { groups, computed, howItWorks, fixIt, version } = data;
  const out = [];
  out.push(`<section class="page cover">
  <div class="cover-text">
    <p class="eyebrow">Rancilio Silvia Pro X</p>
    <h1>Espresso Cup Holder</h1>
    <p class="lede">The parameter guide for the two-piece stand. Each value in the design is listed here with what it does.</p>
  </div>
  ${figure("hero", "The assembled cup holder with a glass cup in the cradle", imgBase)}
  <p class="meta mono">Made from ${SCAD} · ${version}</p>
</section>`);
  out.push(`<section class="page split">
  <div class="text">
    <p class="eyebrow">Overview</p>
    <h2>How it works</h2>
    ${markdown(howItWorks)}
    <p class="small">Axes: X goes across the machine, Y goes into the machine, and Z goes up. Z = 0 is the top of the cup tray. All sizes are in millimeters.</p>
  </div>
  ${figure("exploded", "The legs piece, the cup piece above it, and the glass cup above that", imgBase)}
</section>`);
  for (const g of groups) {
    const fig = GROUP_FIGURE[g.name];
    out.push(`<section class="page split">
  <div class="text">
    <p class="eyebrow">Parameters</p>
    <h2>${esc(g.name)}</h2>
    <p>${esc(GROUP_TEXT[g.name] ?? "")}</p>
    ${paramTable(g)}
  </div>
  ${fig ? figure(fig, `Figure for the ${g.name} parameters`, imgBase) : ""}
</section>`);
  }
  out.push(`<section class="page">
  <p class="eyebrow">Tuning</p>
  <h2>Fit it to your machine</h2>
  ${markdown(fixIt)}
  <h3>Values the design computes</h3>
  <table class="params computed"><tbody>${computed.map((c) => `<tr><td>${esc(c.label)}</td><td class="num">${esc(c.value)}</td></tr>`).join("")}</tbody></table>
  <p class="small">The design is © 2026 Jeremy Collins under CC BY 4.0. The scripts are MIT. Rancilio and Silvia are trademarks of Rancilio Group. This project is not affiliated with Rancilio.</p>
</section>`);
  return out.join("\n");
}

// The web page has the header of the site kit (beetlebug.org/kit/): the theme script, bb.css, and bb.js in the
// head, and the header markup in the body. The Pages workflow copies docs/kit/ to kit/ next to the page.
const KIT_HEAD = "<script>try{var t=localStorage.getItem(\"beetlebug-theme\");if(t==\"light\"||t==\"dark\")document.documentElement.dataset.theme=t}catch(e){}</script>\n<link rel=\"stylesheet\" href=\"kit/bb.css\" />\n<script src=\"kit/bb.js\" defer></script>\n";
const KIT_HEADER = "<header class=\"bb-top\"><div class=\"bb-wrap\">\n  <details class=\"bb-switch\">\n    <summary aria-label=\"beetlebug projects\"><svg width=\"18\" height=\"18\" viewBox=\"0 0 32 32\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" aria-hidden=\"true\"><path d=\"M11 6.5 8.5 3.5M21 6.5l2.5-3\"/><circle cx=\"16\" cy=\"9\" r=\"4\"/><path d=\"M16 13c-5.5 0-8.5 4-8.5 8.5S11 29 16 29s8.5-3 8.5-7.5S21.5 13 16 13Z\"/><path d=\"M16 13v16\"/><path d=\"M7.5 18 4 16.5M7.6 23.5 4 25M24.5 18l3.5-1.5M24.4 23.5 28 25\"/></svg><span>beetlebug</span><span class=\"bb-caret\">\u25be</span></summary>\n    <div class=\"bb-menu\" role=\"menu\">\n      <a class=\"bb-home\" href=\"https://beetlebug.org/\"><span class=\"bb-glyph\"><svg width=\"16\" height=\"16\" viewBox=\"0 0 32 32\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" aria-hidden=\"true\"><path d=\"M11 6.5 8.5 3.5M21 6.5l2.5-3\"/><circle cx=\"16\" cy=\"9\" r=\"4\"/><path d=\"M16 13c-5.5 0-8.5 4-8.5 8.5S11 29 16 29s8.5-3 8.5-7.5S21.5 13 16 13Z\"/><path d=\"M16 13v16\"/><path d=\"M7.5 18 4 16.5M7.6 23.5 4 25M24.5 18l3.5-1.5M24.4 23.5 28 25\"/></svg></span><span class=\"bb-name\">beetlebug.org</span><small>All projects and builds</small></a>\n      <p>Toolkit</p>\n      <a href=\"https://beetlebug.org/ztcl/\"><span class=\"bb-glyph\">tcl</span><span class=\"bb-name\">ztcl</span><small>Tcl in Zig</small></a>\n      <a href=\"https://beetlebug.org/ztk/\"><span class=\"bb-glyph\">tk</span><span class=\"bb-name\">ztk</span><small>Tk in Zig</small></a>\n      <a href=\"https://beetlebug.org/flight-manual/\"><span class=\"bb-glyph\">fm</span><span class=\"bb-name\">Flight Manual</span><small>Docs sites in ztcl</small></a>\n      <a href=\"https://beetlebug.org/hangar-floor/\"><span class=\"bb-glyph\">hf</span><span class=\"bb-name\">Hangar Floor</span><small>Projects run by AI</small></a>\n      <p>Apps</p>\n      <a href=\"https://beetlebug.org/lookout-marine/\"><span class=\"bb-glyph\">lm</span><span class=\"bb-name\">lookout marine</span><small>ENC chartplotter</small></a>\n      <a href=\"https://beetlebug.org/lamplighter/\"><span class=\"bb-glyph\">ll</span><span class=\"bb-name\">Lamplighter</span><small>A platform game in ztk</small></a>\n      <a href=\"https://beetlebug.org/boxedin/\"><span class=\"bb-glyph\">bx</span><span class=\"bb-name\">BoxedIn</span><small>Tiling for macOS</small></a>\n      <a href=\"https://beetlebug.org/dark-alley/\"><span class=\"bb-glyph\">da</span><span class=\"bb-name\">Dark Alley</span><small>A system monitor in ztk</small></a>\n      <a href=\"https://beetlebug.org/ztk-outliner/\"><span class=\"bb-glyph\">ol</span><span class=\"bb-name\">Outliner</span><small>Notes in plain files</small></a>\n      <p>Printing</p>\n      <a href=\"https://zslice.beetlebug.org/docs.html\"><span class=\"bb-glyph\">zs</span><span class=\"bb-name\">zslice</span><small>FDM slicer in Zig</small></a>\n      <a href=\"https://beetlebug.org/projects/printdeck/\"><span class=\"bb-glyph\">pd</span><span class=\"bb-name\">printdeck</span><small>Klipper touch deck</small></a>\n      <p>Builds</p>\n      <a href=\"https://beetlebug.org/mini/\"><span class=\"bb-glyph\">bm</span><span class=\"bb-name\">Bluespeaker Mini</span><small>Printed Bluetooth speaker</small></a>\n      <a href=\"https://beetlebug.org/bittlex/\"><span class=\"bb-glyph\">bt</span><span class=\"bb-name\">Bittle X pod</span><small>Pi add-on for Bittle X</small></a>\n      <a href=\"https://beetlebug.org/espresso-cup-holder/\" aria-current=\"page\"><span class=\"bb-glyph\">ec</span><span class=\"bb-name\">Espresso cup holder</span><small>Printed cup stand</small></a>\n      <p>Images</p>\n      <a href=\"https://beetlebug.org/go-dims/\"><span class=\"bb-glyph\">gd</span><span class=\"bb-name\">go-dims</span><small>Image server in Go</small></a>\n      <a href=\"https://beetlebug.org/mod_dims/\"><span class=\"bb-glyph\">md</span><span class=\"bb-name\">mod_dims</span><small>Image module for Apache</small></a>\n    </div>\n  </details>\n  <span class=\"bb-sep\">/</span>\n  <a class=\"bb-logo\" href=\"./\"><span class=\"bb-glyph\">ec</span><span class=\"bb-logo-name\">Espresso cup holder</span></a>\n  <nav class=\"bb-links\" aria-label=\"Site\"><a href=\"https://beetlebug.org/projects/espresso-cup-holder/\">Build guide</a><a href=\"files/parameter_guide.pdf\">PDF</a><a href=\"https://github.com/beetlebugorg/espresso-cup-holder\">GitHub</a><button class=\"bb-theme\" type=\"button\"></button></nav>\n</div></header>";

function doc({ title, css, body, site }) {
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>${esc(title)}</title>
<meta name="description" content="A two-piece printed stand that holds a glass espresso cup under the spouts of a Rancilio Silvia Pro X." />
${site ? KIT_HEAD : ""}<style>${css}</style>
</head>
<body class="${site ? "site" : "print"}">
${site ? KIT_HEADER : ""}
<main>
${body}
</main>
</body>
</html>
`;
}

function downloads() {
  const files = [
    ["Legs piece (STL)", "silvia_cup_holder_legs.stl"],
    ["Cup piece for Cura (3MF)", "silvia_cup_holder_cup.3mf"],
    ["Fit test, hub (STL)", "silvia_cup_holder_fit_legs.stl"],
    ["Fit test, pedestal (STL)", "silvia_cup_holder_fit_cup.stl"],
    ["Parameter guide (PDF)", "parameter_guide.pdf"],
  ];
  return `<section class="page">
  <p class="eyebrow">Files</p>
  <h2>Downloads</h2>
  <ul class="files">${files.map(([l, f]) => `<li><a href="files/${f}" download>${esc(l)}</a></li>`).join("")}</ul>
  <p>The OpenSCAD and FreeCAD sources are in the <a href="https://github.com/beetlebugorg/espresso-cup-holder">repository</a>.</p>
</section>`;
}

// ---------- run ----------

async function main() {
  if (!CHROMIUM) throw new Error("No Chromium found. Set CHROMIUM to its path.");
  rmSync(BUILD, { recursive: true, force: true });
  mkdirSync(BUILD, { recursive: true });

  const groups = readParameters();
  const groupY = Number(groups.flatMap((g) => g.params).find((p) => p.name === "group_y")?.value);
  if (!Number.isFinite(groupY)) throw new Error("group_y is not a number in the design.");
  const data = {
    groups,
    computed: readComputed(),
    howItWorks: readmeSection("How it works"),
    fixIt: readmeSection("Fit it to your machine").split(/\n\nTo make the print files/)[0],
    version: (() => {
      try {
        return execFileSync("git", ["log", "-1", "--format=%cs %h", "--", SCAD], { encoding: "utf8" }).trim() || "not committed";
      } catch {
        return "not committed";
      }
    })(),
  };
  console.log(`Read ${groups.reduce((n, g) => n + g.params.length, 0)} parameters in ${groups.length} groups.`);

  console.log("Exporting meshes:");
  exportMeshes();

  const server = await serve();
  const base = `http://127.0.0.1:${server.address().port}`;
  const browser = await chromium.launch({ executablePath: CHROMIUM, args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--no-sandbox"] });
  try {
    console.log("Rendering figures:");
    await renderFigures(browser, base, figures(groupY));

    const css = readFileSync(`${GUIDE}/guide.css`, "utf8");
    // The PDF: light theme, A4 landscape, one section per page.
    writeFileSync(`${BUILD}/print.html`, doc({ title: "Espresso Cup Holder · parameter guide", css, body: pages(data, `/${IMG}`), site: false }));
    const page = await browser.newPage();
    await page.goto(`${base}/${BUILD}/print.html`, { waitUntil: "load" });
    await page.emulateMedia({ media: "print", colorScheme: "light" });
    await page.pdf({
      path: "docs/parameter_guide.pdf",
      format: "A4",
      landscape: true,
      printBackground: true,
      displayHeaderFooter: true,
      headerTemplate: "<span></span>",
      footerTemplate: `<div style="width:100%;font:8px ui-monospace,Menlo,monospace;color:#80868d;padding:0 14mm;display:flex;justify-content:space-between"><span>Espresso Cup Holder · parameter guide</span><span class="pageNumber"></span></div>`,
      margin: { top: "12mm", bottom: "14mm", left: "14mm", right: "14mm" },
    });
    await page.close();
    console.log("Wrote docs/parameter_guide.pdf.");

    // The web page: the same sections, with a light and a dark theme.
    // The figures stay in docs/img/guide/. The Pages workflow copies them to img/ next to the page.
    rmSync(SITE, { recursive: true, force: true });
    mkdirSync(SITE, { recursive: true });
    writeFileSync(`${SITE}/index.html`, doc({ title: "Espresso Cup Holder", css, body: pages(data, "img") + downloads(), site: true }));
    console.log(`Wrote ${SITE}/index.html.`);
  } finally {
    await browser.close();
    server.close();
  }
}

await main();
