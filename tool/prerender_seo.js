#!/usr/bin/env node
/**
 * Post-build SEO pre-renderer for Flutter Web (`build/web`).
 *
 * Usage:
 *   flutter build web
 *   node tool/prerender_seo.js
 *
 * Generates route-specific HTML files in `build/web/` for:
 *   - /ask-gita
 *   - /chapter/<1..18>
 *   - /chapter/<1..18>/verse/<1..N>
 *
 * Each page keeps the full Flutter Web bootstrap (`<base href="/">`) while
 * providing unique `<title>`, `<meta name="description">`, Open Graph tags,
 * and semantic `<noscript>` verse content for search engines and link previews.
 */

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const BUILD_WEB = path.join(ROOT, 'build', 'web');
const INDEX_PATH = path.join(BUILD_WEB, 'index.html');
const GITA_DIR = path.join(ROOT, 'gita');
const BASE_URL = 'https://bhagavad-gita-india.web.app';

function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function truncate(str, maxLen = 158) {
  const clean = String(str ?? '').replace(/\s+/g, ' ').trim();
  if (clean.length <= maxLen) return clean;
  return clean.slice(0, maxLen - 3).trimEnd() + '...';
}

function injectRouteSeo(templateHtml, { routePath, title, description, bodyHtml }) {
  const canonicalUrl = `${BASE_URL}${routePath}`;
  const safeTitle = escapeHtml(title);
  const safeDesc = escapeHtml(truncate(description, 158));

  let html = templateHtml;
  html = html.replace(/<base href="[^"]*">/, '<base href="/">');
  html = html.replace(/<title>[\s\S]*?<\/title>/, `<title>${safeTitle}</title>`);
  html = html.replace(
    /<meta name="title" content="[^"]*">/,
    `<meta name="title" content="${safeTitle}">`
  );
  html = html.replace(
    /<meta name="description" content="[^"]*">/,
    `<meta name="description" content="${safeDesc}">`
  );
  html = html.replace(
    /<meta property="og:title" content="[^"]*">/,
    `<meta property="og:title" content="${safeTitle}">`
  );
  html = html.replace(
    /<meta property="og:description" content="[^"]*">/,
    `<meta property="og:description" content="${safeDesc}">`
  );
  html = html.replace(
    /<meta property="og:url" content="[^"]*">/,
    `<meta property="og:url" content="${canonicalUrl}">`
  );
  html = html.replace(
    /<meta property="twitter:title" content="[^"]*">/,
    `<meta property="twitter:title" content="${safeTitle}">`
  );
  html = html.replace(
    /<meta property="twitter:description" content="[^"]*">/,
    `<meta property="twitter:description" content="${safeDesc}">`
  );
  html = html.replace(
    /<meta property="twitter:url" content="[^"]*">/,
    `<meta property="twitter:url" content="${canonicalUrl}">`
  );
  html = html.replace(
    /<noscript>[\s\S]*?<\/noscript>/,
    `<noscript><main style="max-width:720px;margin:40px auto;padding:20px;font-family:system-ui,sans-serif;">${bodyHtml}</main></noscript>`
  );
  return html;
}

function writeRoutePage(routePath, html) {
  const outDir = path.join(BUILD_WEB, routePath.replace(/^\//, ''));
  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(path.join(outDir, 'index.html'), html, 'utf8');
}

function main() {
  if (!fs.existsSync(INDEX_PATH)) {
    console.error('build/web/index.html not found. Run `flutter build web` first.');
    process.exit(1);
  }

  const requiredFiles = ['chapters.json', 'shlokas.json', 'commentary.json'];
  const missing = requiredFiles.filter(
    (f) => !fs.existsSync(path.join(GITA_DIR, f))
  );
  if (missing.length > 0) {
    console.log(
      `Skipping SEO pre-rendering: missing ${missing.join(', ')} in ${GITA_DIR}`
    );
    return;
  }

  const templateHtml = fs.readFileSync(INDEX_PATH, 'utf8');
  const chapters = JSON.parse(
    fs.readFileSync(path.join(GITA_DIR, 'chapters.json'), 'utf8')
  );
  const shlokasData = JSON.parse(
    fs.readFileSync(path.join(GITA_DIR, 'shlokas.json'), 'utf8')
  );
  const commentaryData = JSON.parse(
    fs.readFileSync(path.join(GITA_DIR, 'commentary.json'), 'utf8')
  );

  const shlokasByChapter = new Map(
    shlokasData.map((c) => [c.chapter_number, c.shlokas])
  );
  const commByRef = new Map();
  for (const ch of commentaryData) {
    for (const v of ch.shlokas) {
      commByRef.set(`${ch.chapter_number}.${v.verse_number}`, v);
    }
  }

  let count = 0;

  // /ask-gita
  writeRoutePage(
    '/ask-gita',
    injectRouteSeo(templateHtml, {
      routePath: '/ask-gita',
      title: 'Gita AI — Ask Srimad Bhagavad Gita | श्रीमद् भगवद् गीता',
      description:
        'Ask questions about karma, dharma, mind, and life. Instant local-first Bhagavad Gita AI with verified verse citations.',
      bodyHtml:
        '<h1>Gita AI — Srimad Bhagavad Gita</h1><p>Ask questions and explore cited shlokas across all 18 chapters.</p><p><a href="/">All Chapters</a></p>',
    })
  );
  count++;

  for (const ch of chapters) {
    const cn = ch.chapter_number;
    const chTitle = ch.translation || ch.transliteration || ch.name || `Chapter ${cn}`;
    const chMeaning = ch.meaning?.en || '';
    const chSummary = ch.summary?.en || chMeaning;
    const verses = shlokasByChapter.get(cn) || [];

    const verseLinks = verses
      .map((v) => `<a href="/chapter/${cn}/verse/${v.verse_number}">BG ${cn}.${v.verse_number}</a>`)
      .join(' · ');

    writeRoutePage(
      `/chapter/${cn}`,
      injectRouteSeo(templateHtml, {
        routePath: `/chapter/${cn}`,
        title: `Bhagavad Gita Chapter ${cn}: ${chTitle} (${ch.name || ''})`,
        description: chSummary,
        bodyHtml: `<h1>Chapter ${cn}: ${escapeHtml(chTitle)}</h1><p>${escapeHtml(chSummary)}</p><nav>${verseLinks}</nav>`,
      })
    );
    count++;

    for (const v of verses) {
      const vn = v.verse_number;
      const comm = commByRef.get(`${cn}.${vn}`) || {};
      const meaning = comm.etsga || comm.etssa || v.englishmeaning || '';
      const sanskrit = v.shlok || '';
      writeRoutePage(
        `/chapter/${cn}/verse/${vn}`,
        injectRouteSeo(templateHtml, {
          routePath: `/chapter/${cn}/verse/${vn}`,
          title: `Bhagavad Gita ${cn}.${vn} — ${chTitle} | Meaning & Shloka`,
          description: meaning || sanskrit,
          bodyHtml: `<h1>Bhagavad Gita ${cn}.${vn}</h1><p>${escapeHtml(sanskrit)}</p><p>${escapeHtml(meaning)}</p><p><a href="/chapter/${cn}">Back to Chapter ${cn}</a></p>`,
        })
      );
      count++;
    }
  }

  console.log(`Pre-rendered ${count} SEO route pages in build/web/`);
}

main();
