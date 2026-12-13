#!/usr/bin/env node

import { execSync } from 'node:child_process';
import { copyFileSync, readFileSync, readdirSync, mkdirSync, existsSync } from 'node:fs';
import { join, basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PDFDocument } from 'pdf-lib';

const __dirname = fileURLToPath(new URL('.', import.meta.url));
const rootDir = join(__dirname, '..');
const srcDir = join(rootDir, 'src', 'thematiques');
const distDir = join(rootDir, 'dist');

// Ensure dist directory exists
if (!existsSync(distDir)) {
  mkdirSync(distDir, { recursive: true });
}

// Get all markdown files in thematiques directory
const files = readdirSync(srcDir).filter(f => f.endsWith('.md'));

// Build each thematique
for (const file of files) {
  const name = basename(file, '.md');
  const inputPath = join(srcDir, file);
  
  console.log(`Building: ${name}`);
  
  // Build HTML
  execSync(`marp "${inputPath}" --html --template bespoke --bespoke.progress --output "${join(distDir, name + '.html')}"`, {
    stdio: 'inherit',
    cwd: rootDir
  });
  
  // Combine the presentation slides into compact printable pages.
  const source = readFileSync(inputPath, 'utf8')
    .replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, '')
    .replace(/<style>[\s\S]*?<\/style>/, '')
    .replace(/<!-- _class: lead -->/, '');
  const slides = [''];
  let fence = '';
  for (const line of source.trim().split(/\r?\n/)) {
    const marker = line.match(/^ {0,3}(`{3,}|~{3,})(.*)$/);
    if (marker) {
      if (!fence) fence = marker[1];
      else if (marker[1][0] === fence[0] && marker[1].length >= fence.length && !marker[2].trim()) fence = '';
    }
    if (!fence && /^---\s*$/.test(line)) slides.push('');
    else slides[slides.length - 1] += `${line}\n`;
  }
  const totalLength = slides.reduce((sum, slide) => sum + slide.length, 0);
  let length = 0;
  let split = 1;
  let bestDifference = Infinity;
  for (let i = 0; i < slides.length - 1; i++) {
    length += slides[i].length;
    const difference = Math.abs(totalLength / 2 - length);
    if (difference < bestDifference) {
      split = i + 1;
      bestDifference = difference;
    }
  }
  const pdfPath = join(distDir, name + '.pdf');
  const renderPdf = input => execSync(`marp - --html --pdf --pdf-outlines --theme "${join(rootDir, 'scripts', 'print.css')}" --output "${pdfPath}"`, {
    input,
    stdio: ['pipe', 'inherit', 'inherit'],
    cwd: rootDir
  });
  const singlePage = `---\nmarp: true\n---\n\n${slides.join('\n\n')}

<script>
window.addEventListener('load', () => {
  const section = document.querySelector('section');
  const bounds = section.getBoundingClientRect();
  const style = getComputedStyle(section);
  const scale = bounds.width / section.offsetWidth;
  const right = bounds.right - parseFloat(style.paddingRight) * scale;
  const bottom = bounds.bottom - parseFloat(style.paddingBottom) * scale;
  const overflow = section.scrollWidth > section.clientWidth || section.scrollHeight > section.clientHeight ||
    [...section.querySelectorAll('*')].some(element =>
      [...element.getClientRects()].some(rect => rect.right > right + 1 || rect.bottom > bottom + 1));
  if (overflow) {
    const marker = document.querySelector('svg[data-marpit-svg]').cloneNode(false);
    document.body.appendChild(marker);
  }
});
</script>`;
  renderPdf(singlePage);
  const pdf = await PDFDocument.load(readFileSync(pdfPath));
  if (pdf.getPageCount() > 1) {
    const printSource = `---\nmarp: true\n---\n\n${slides.slice(0, split).join('\n\n')}\n\n---\n\n${slides.slice(split).join('\n\n')}`;
    renderPdf(printSource);
  }
  
  // Build PPTX
  execSync(`marp "${inputPath}" --html --pptx --output "${join(distDir, name + '.pptx')}"`, {
    stdio: 'inherit',
    cwd: rootDir
  });
  
  console.log(`  ✓ ${name}.html, ${name}.pdf, ${name}.pptx`);
}

// Copy the landing page and its assets to dist
copyFileSync(join(rootDir, 'src', 'index.html'), join(distDir, 'index.html'));
copyFileSync(join(rootDir, 'src', 'fonctionnement.html'), join(distDir, 'fonctionnement.html'));
copyFileSync(join(rootDir, 'src', 'favicon.ico'), join(distDir, 'favicon.ico'));
mkdirSync(join(distDir, 'logos'), { recursive: true });
copyFileSync(join(rootDir, 'src', 'logos', 'fiche-code.svg'), join(distDir, 'logos', 'fiche-code.svg'));
console.log('\n✓ Copied index.html and logo assets to dist');

// Publish the feed and the standalone retrieval scripts alongside the PDFs.
await import('./update-rss.js');
mkdirSync(join(distDir, 'scripts'), { recursive: true });
for (const file of ['download-pdfs.py', 'download-pdfs.ps1', 'install-download-task.sh', 'install-download-task.ps1']) {
  copyFileSync(join(rootDir, 'scripts', file), join(distDir, 'scripts', file));
}

console.log('\nBuild completed successfully!');
