#!/usr/bin/env node

import { execFileSync } from 'node:child_process';
import { readdirSync, readFileSync, statSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join, basename } from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const dist = join(root, 'dist');
const site = 'https://tiogars.github.io/cheatsheets/';
const escape = value => String(value).replace(/[<>&"']/g, char => ({
  '<': '&lt;', '>': '&gt;', '&': '&amp;', '"': '&quot;', "'": '&apos;'
}[char]));

mkdirSync(dist, { recursive: true });
const commonDate = execFileSync('git', ['log', '-1', '--format=%cI', '--',
  'scripts/build.js', 'scripts/print.css', 'package.json', 'pnpm-lock.yaml'], { cwd: root, encoding: 'utf8' }).trim();
const items = readdirSync(join(root, 'src/thematiques')).filter(file => file.endsWith('.md')).map(file => {
  const name = basename(file, '.md');
  const source = `src/thematiques/${file}`;
  const date = execFileSync('git', ['log', '-1', '--format=%cI', '--', source], { cwd: root, encoding: 'utf8' }).trim();
  const updated = new Date(Math.max(new Date(date || statSync(join(root, source)).mtime).getTime(),
    commonDate ? new Date(commonDate).getTime() : 0));
  const title = readFileSync(join(root, source), 'utf8').match(/^#\s+(.+)$/m)?.[1] || name;
  const pdf = `${site}${encodeURIComponent(name)}.pdf`;
  const size = statSync(join(dist, `${name}.pdf`)).size;
  return { updated, xml: `    <item>
      <title>${escape(title)}</title>
      <link>${escape(pdf)}</link>
      <guid isPermaLink="true">${escape(pdf)}</guid>
      <pubDate>${updated.toUTCString()}</pubDate>
      <enclosure url="${escape(pdf)}" length="${size}" type="application/pdf"/>
    </item>` };
}).sort((a, b) => b.updated - a.updated);

writeFileSync(join(dist, 'rss.xml'), `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
  <channel>
    <title>Cheatsheets — Documents PDF à jour</title>
    <link>${site}</link>
    <description>Fiches de référence en français et dates de mise à jour.</description>
    <language>fr</language>
    <atom:link href="${site}rss.xml" rel="self" type="application/rss+xml"/>
${items.length ? `    <lastBuildDate>${items[0].updated.toUTCString()}</lastBuildDate>\n` : ''}${items.map(item => item.xml).join('\n')}
  </channel>
</rss>
`, 'utf8');
console.log('✓ Flux RSS généré dans dist/rss.xml');
