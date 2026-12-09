#!/usr/bin/env node
// Serves _site/ under the same base path GitHub Pages uses (/Gym-App/), for previews and tests.
//   node site/serve.mjs [port]     (default 4173)
import { createServer } from "node:http";
import { gzipSync } from "node:zlib";
import { readFile, stat } from "node:fs/promises";
import { join, extname, normalize, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "_site");
const base = JSON.parse(await readFile(join(dirname(fileURLToPath(import.meta.url)), "site.config.json"), "utf8")).basePath;
const port = Number(process.argv[2] ?? process.env.PORT ?? 4173);
const types = {
  ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript", ".json": "application/json",
  ".svg": "image/svg+xml", ".png": "image/png", ".jpg": "image/jpeg", ".webp": "image/webp",
  ".mp4": "video/mp4", ".webm": "video/webm", ".xml": "application/xml", ".txt": "text/plain",
};

createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  if (url.pathname === "/") return res.writeHead(302, { location: base + "/" }).end();
  if (!url.pathname.startsWith(base + "/")) return notFound(res);
  let path = normalize(join(root, decodeURIComponent(url.pathname.slice(base.length))));
  if (!path.startsWith(root)) return notFound(res);
  try {
    if ((await stat(path)).isDirectory()) path = join(path, "index.html");
    let body = await readFile(path);
    const type = types[extname(path)] ?? "application/octet-stream";
    const headers = { "content-type": type, "cache-control": "max-age=600" };
    // GitHub Pages compresses text and caches for ten minutes; doing the same keeps local
    // measurements (Lighthouse) honest about what visitors get.
    if (/text|javascript|json|xml|svg/.test(type) && /gzip/.test(req.headers["accept-encoding"] ?? "")) {
      body = gzipSync(body);
      headers["content-encoding"] = "gzip";
    }
    res.writeHead(200, headers).end(body);
  } catch {
    notFound(res);
  }
}).listen(port, () => console.log(`Serving _site at http://localhost:${port}${base}/`));

async function notFound(res) {
  res.writeHead(404, { "content-type": "text/html; charset=utf-8" }).end(await readFile(join(root, "404.html")).catch(() => "Not found"));
}
