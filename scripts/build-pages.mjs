import { cp, mkdir, readdir, readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const output = path.join(root, 'docs');
const base = '/germes';
const entries = await readdir(root, { withFileTypes: true });
const excluded = new Set(['.git', '.github', '.codebase-memory', 'docs', 'scripts', 'README.md', '.gitignore']);
await mkdir(output, { recursive: true });
for (const entry of entries) {
  if (excluded.has(entry.name) || entry.name.endsWith('.log')) continue;
  await cp(path.join(root, entry.name), path.join(output, entry.name), { recursive: true });
}

// The supplied archive is a Next.js static export built for the domain root.
// Prefix public URLs for project Pages and keep navigation on exported HTML pages.
const navigation = `<script>document.addEventListener('click',function(e){if(e.defaultPrevented||e.button!==0||e.ctrlKey||e.metaKey||e.shiftKey||e.altKey)return;var a=e.target.closest('a[href]');if(!a||a.target||a.hasAttribute('download'))return;var u=new URL(a.href,location.href);if(u.origin!==location.origin||u.pathname===location.pathname)return;if(!u.pathname.startsWith('${base}/'))u.pathname='${base}'+u.pathname;e.preventDefault();e.stopImmediatePropagation();location.assign(u.href)},true)</script>`;
async function adapt(directory) {
  for (const entry of await readdir(directory, { withFileTypes: true })) {
    const file = path.join(directory, entry.name);
    if (entry.isDirectory()) { await adapt(file); continue; }
    if (!/\.(html|txt|js|css|svg)$/.test(entry.name)) continue;
    let text = await readFile(file, 'utf8');
    // Include escaped URLs in Next's serialized server component payloads.
    text = text.replace(/\/(?:_next|images|brand|icons)\//g, match => `${base}${match}`);
    if (/\.(html|txt)$/.test(entry.name)) {
      text = text.replace(/((?:href|src|action|poster)=\\?")\/(?!\/|germes(?:\/|\\?"))/g, `$1${base}/`);
      text = text.replace(/(url\(["']?)\/(?!\/|germes\/)/g, `$1${base}/`);
    }
    if (entry.name.endsWith('.html')) text = text.replace('</head>', `${navigation}</head>`);
    await writeFile(file, text);
  }
}
await adapt(output);
await writeFile(path.join(output, '.nojekyll'), '');
console.log('Pages artifact ready: docs/');
