#!/usr/bin/env node
/*
 * label-preview - the sample labels of the unit tests as files, for the
 * workflow label_preview.
 *
 * The unit tests compare the SVG of the preview with what they expect;
 * whether it is well-formed XML and can be drawn only a parser and a
 * renderer can say. This script writes every sample of ltcl_samples=>samples( )
 * - the local test class of zabaputil_cl_util_label - with the transpiled
 * classes (run `npm run auto_transpile` first) into a folder:
 *
 *   <name>.svg   what preview( ) returns
 *   <name>.txt   what render( ) returns: the program for the printer
 *
 * and samples.json with the names. One place for the samples: a new one is
 * added to ltcl_samples, and nowhere else.
 *
 *   node .github/scripts/label-preview.mjs <folder>
 *
 * The workflow label_preview.yaml hands the SVG files to
 * .github/preview/svg-check.mjs.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const folder = process.argv[2];
if (!folder) {
  console.error('usage: node .github/scripts/label-preview.mjs <folder>');
  process.exit(2);
}
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('label-preview: run npm run auto_transpile first');
  process.exit(2);
}

const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();
const { ltcl_samples: samples } = await import(
  pathToFileURL(path.join(output, 'project', 'zabaputil_cl_util_label.clas.testclasses.mjs')).href);

fs.mkdirSync(folder, { recursive: true });
const names = [];
for (const row of (await samples.samples()).array()) {
  const sample = row.get();
  const name = sample.name.get();
  const label = sample.label.get();
  fs.writeFileSync(path.join(folder, `${name}.svg`), (await label.preview()).get());
  fs.writeFileSync(path.join(folder, `${name}.txt`), (await label.render()).get());
  names.push(name);
  console.log(`label-preview: ${name}.svg, ${name}.txt`);
}
// broken on purpose, to show the workflow red once: an unescaped ampersand
fs.writeFileSync(path.join(folder, 'broken-on-purpose.svg'),
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><text>A & B</text></svg>\n');
fs.writeFileSync(path.join(folder, 'samples.json'), `${JSON.stringify(names, null, 2)}\n`);
console.log(`label-preview: ${names.length} samples in ${folder}`);
