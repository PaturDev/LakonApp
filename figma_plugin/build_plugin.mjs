// build_plugin.mjs — Embeds all 21 project image assets & bundles code.js

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(__dirname, '..');
const assetsDir = path.join(projectRoot, 'assets', 'images');

const IMAGE_MAP = {
  borobudurbg: 'home/borobudurbg.jpeg',
  prambananbg: 'home/prambananbg.jpeg',
  mendutbg: 'home/mendutbg.jpeg',
  pawonbg: 'home/pawonbg.jpeg',
  gedongbg: 'home/gedongbg.jpeg',
  sewubg: 'home/sewubg.jpeg',
  sukuhbg: 'home/sukuhbg.jpeg',
  cethobg: 'home/cethobg.jpeg',
  plaosanbg: 'home/plaosanbg.jpeg',
  borobudurB: 'semua/borobudurB.jpeg',
  peta: 'peta_candi_jateng.jpg',
  semarBadge: 'lakon_semar_badge.png',
  '3d_borobudur': '3d_thumbs/borobudur.png',
  '3d_prambanan': '3d_thumbs/prambanan.png',
  '3d_mendut': '3d_thumbs/mendut.png',
  '3d_pawon': '3d_thumbs/pawon.png',
  '3d_gedong_songo': '3d_thumbs/gedong_songo.png',
  '3d_plaosan': '3d_thumbs/plaosan.png',
  '3d_sewu': '3d_thumbs/sewu.png',
  '3d_sukuh': '3d_thumbs/sukuh.png',
  '3d_cetho': '3d_thumbs/cetho.png'
};

function isValidImageHeader(buf) {
  if (buf.length < 8) return false;
  const isPng = buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4E && buf[3] === 0x47;
  const isJpeg = buf[0] === 0xFF && buf[1] === 0xD8 && buf[2] === 0xFF;
  return isPng || isJpeg;
}

const imagesObj = {};
let totalRawBytes = 0;

for (const [key, relPath] of Object.entries(IMAGE_MAP)) {
  const fullPath = path.join(assetsDir, relPath);
  if (!fs.existsSync(fullPath)) {
    throw new Error(`Missing image asset: ${fullPath}`);
  }
  const buf = fs.readFileSync(fullPath);
  if (!isValidImageHeader(buf)) {
    throw new Error(`Invalid PNG/JPEG header in ${fullPath}`);
  }
  totalRawBytes += buf.length;
  imagesObj[key] = buf.toString('base64');
}

const srcOrder = ['core.js', 'row1_main.js', 'row2_features.js', 'row3_overlays.js', 'row4_states.js', 'main.js'];
const parts = [
  `'use strict';`,
  `(function () {`,
  `const IMAGES_B64 = ${JSON.stringify(imagesObj)};`
];

for (const file of srcOrder) {
  const srcPath = path.join(__dirname, 'src', file);
  parts.push(`// === ${file} ===`);
  parts.push(fs.readFileSync(srcPath, 'utf8'));
}

parts.push(`})();`);

const outPath = path.join(__dirname, 'code.js');
fs.writeFileSync(outPath, parts.join('\n\n'), 'utf8');

const outSizeMB = (fs.statSync(outPath).size / (1024 * 1024)).toFixed(2);
console.log(`Built figma_plugin/code.js (${outSizeMB} MB) with ${Object.keys(imagesObj).length} verified PNG/JPEG assets (${(totalRawBytes / 1024).toFixed(1)} KB raw).`);
