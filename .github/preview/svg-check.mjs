#!/usr/bin/env node
/*
 * svg-check - every SVG of a folder parsed as XML and drawn, for the
 * workflow label_preview.
 *
 *   node .github/preview/svg-check.mjs <folder>
 *
 * Each <name>.svg is parsed by saxes, a strict XML parser - any error of
 * well-formedness fails - and drawn by resvg into <name>.png, one pixel per
 * dot of the printer (the width of the viewBox); a file resvg cannot draw,
 * or draws empty, fails too. Both tools are
 * pinned in .github/preview/package-lock.json and run here, in the workflow:
 * no rendering service is called.
 *
 * Before the files of the folder, the check is given a broken SVG of its
 * own and has to reject it - so that a run cannot be green because the
 * check matched nothing.
 */
import fs from 'node:fs';
import path from 'node:path';
import { SaxesParser } from 'saxes';
import { Resvg } from '@resvg/resvg-js';

const folder = process.argv[2];
if (!folder || !fs.existsSync(folder)) {
  console.error('usage: node .github/preview/svg-check.mjs <folder>');
  process.exit(2);
}

// the errors of one SVG: empty when it is well-formed and drawn
function check(text) {
  const errors = [];
  const parser = new SaxesParser({ xmlns: true });
  parser.on('error', (e) => errors.push(`XML: ${e.message}`));
  let root = null;
  let width = 0;
  parser.on('opentag', (tag) => {
    if (root === null) root = tag;
  });
  try {
    parser.write(text).close();
  } catch (e) {
    errors.push(`XML: ${e.message}`);
  }
  if (errors.length) return { errors };
  if (!root || root.local !== 'svg' || root.uri !== 'http://www.w3.org/2000/svg') {
    return { errors: ['XML: the root is no svg element of the SVG namespace'] };
  }
  width = Number(String(root.attributes.viewBox?.value ?? '').split(/\s+/)[2]);
  if (!(width > 0)) return { errors: ['SVG: no viewBox with a width'] };
  try {
    const resvg = new Resvg(text, {
      fitTo: { mode: 'width', value: width },
      background: 'white',
      font: { loadSystemFonts: true, defaultFontFamily: 'DejaVu Sans' },
    });
    const image = resvg.render();
    if (image.width === 0 || image.height === 0) errors.push('resvg: an empty picture');
    return { errors, png: image.asPng(), width: image.width, height: image.height };
  } catch (e) {
    return { errors: [`resvg: ${e.message ?? e}`] };
  }
}

// the check itself: a broken file has to be rejected
const broken = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><rect width="10" height="10"></svg>\n';
if (check(broken).errors.length === 0) {
  console.error('svg-check: a broken SVG was not rejected - the check does not work');
  process.exit(1);
}
console.log('svg-check: the broken SVG of the check was rejected, as it should be');

const files = fs.readdirSync(folder).filter((f) => f.endsWith('.svg')).sort();
if (files.length === 0) {
  console.error(`svg-check: no SVG in ${folder}`);
  process.exit(1);
}
let failed = 0;
for (const file of files) {
  const result = check(fs.readFileSync(path.join(folder, file), 'utf8'));
  if (result.errors.length) {
    failed += 1;
    for (const error of result.errors) console.error(`svg-check: ${file}: ${error}`);
    continue;
  }
  fs.writeFileSync(path.join(folder, file.replace(/\.svg$/, '.png')), result.png);
  console.log(`svg-check: ${file} - well-formed, drawn ${result.width} x ${result.height}`);
}
console.log(`svg-check: ${files.length - failed} of ${files.length} files well-formed and drawn`);
process.exit(failed ? 1 : 0);
