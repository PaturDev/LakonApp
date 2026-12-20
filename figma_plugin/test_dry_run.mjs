// test_dry_run.mjs — Strict Figma Desktop Plugin API simulator & invariant verifier

import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// 1. Validate manifest.json & ui.html
const manifestPath = path.join(__dirname, 'manifest.json');
const uiPath = path.join(__dirname, 'ui.html');
const codePath = path.join(__dirname, 'code.js');

const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
assert.equal(manifest.api, '1.0.0');
assert.equal(manifest.main, 'code.js');
assert.equal(manifest.ui, 'ui.html');
assert.equal(manifest.documentAccess, 'dynamic-page');
assert.deepEqual(manifest.networkAccess, { allowedDomains: ['none'] });
const uiHtml = fs.readFileSync(uiPath, 'utf8');
assert.ok(uiHtml.includes("type: 'generate'"), 'ui.html must post generate message');

// 2. Strict Figma Plugin API mock
const loadedFonts = new Set();
const createdImages = new Map();
const createdVariables = [];
const collections = [];
let nextId = 1;

function makeNode(type, name) {
  const base = {
    id: `1:${nextId++}`,
    type,
    name: name || type,
    x: 0,
    y: 0,
    width: 100,
    height: 100,
    fills: type === 'FRAME' || type === 'RECTANGLE' || type === 'ELLIPSE' ? [{ type: 'SOLID', color: { r: 1, g: 1, b: 1 } }] : [],
    strokes: [],
    strokeWeight: 0,
    opacity: 1,
    clipsContent: false,
    children: [],
    parent: null,
    layoutMode: 'NONE',
    layoutSizingHorizontal: 'FIXED',
    layoutSizingVertical: 'FIXED',
    resize(w, h) {
      assert.ok(Number.isFinite(w) && w > 0, `Invalid width ${w} on ${this.name}`);
      assert.ok(Number.isFinite(h) && h > 0, `Invalid height ${h} on ${this.name}`);
      this.width = w;
      this.height = h;
    },
    appendChild(child) {
      if (child.parent) {
        child.parent.children = child.parent.children.filter((c) => c !== child);
      }
      child.parent = this;
      this.children.push(child);
    },
    remove() {
      if (this.parent) {
        this.parent.children = this.parent.children.filter((c) => c !== this);
        this.parent = null;
      }
    },
    clone() {
      const copy = makeNode(this.type, this.name);
      Object.assign(copy, {
        width: this.width,
        height: this.height,
        fills: JSON.parse(JSON.stringify(this.fills || [])),
        strokes: JSON.parse(JSON.stringify(this.strokes || [])),
        strokeWeight: this.strokeWeight,
        cornerRadius: this.cornerRadius,
        clipsContent: this.clipsContent,
        layoutMode: this.layoutMode
      });
      for (const ch of this.children) {
        copy.appendChild(ch.clone());
      }
      return copy;
    }
  };

  // Enforce: FILL sizing only allowed when already inside an auto-layout parent
  let _hSizing = 'FIXED';
  let _vSizing = 'FIXED';
  Object.defineProperty(base, 'layoutSizingHorizontal', {
    get() { return _hSizing; },
    set(val) {
      if (val === 'FILL') {
        assert.ok(base.parent && base.parent.layoutMode && base.parent.layoutMode !== 'NONE',
          `layoutSizingHorizontal='FILL' set on ${base.name} without auto-layout parent`);
      }
      _hSizing = val;
    }
  });
  Object.defineProperty(base, 'layoutSizingVertical', {
    get() { return _vSizing; },
    set(val) {
      if (val === 'FILL') {
        assert.ok(base.parent && base.parent.layoutMode && base.parent.layoutMode !== 'NONE',
          `layoutSizingVertical='FILL' set on ${base.name} without auto-layout parent`);
      }
      _vSizing = val;
    }
  });

  if (type === 'TEXT') {
    let _chars = '';
    base.fontName = { family: 'Inter', style: 'Regular' };
    Object.defineProperty(base, 'characters', {
      get() { return _chars; },
      set(val) {
        const sig = `${base.fontName.family}::${base.fontName.style}`;
        assert.ok(loadedFonts.has(sig), `Font ${sig} not loaded before setting characters`);
        _chars = String(val);
      }
    });
  }

  return base;
}

const page1 = makeNode('PAGE', 'Page 1');
page1.loadAsync = async () => {};
const pages = [page1];
let currentPage = page1;
let doneMessage = null;
let errorMessage = null;
let viewportNodes = [];

const figmaMock = {
  __html__: uiHtml,
  createAutoLayout: undefined, // Forbidden API
  showUI() {},
  notify(msg, opts) {
    if (opts && opts.error) errorMessage = msg;
  },
  ui: {
    onmessage: null,
    postMessage(msg) {
      if (msg.type === 'done') doneMessage = msg;
      if (msg.type === 'error') errorMessage = msg.message;
    }
  },
  get currentPage() { return currentPage; },
  set currentPage(_val) {
    throw new Error('Synchronous figma.currentPage setter is forbidden under dynamic-page! Use setCurrentPageAsync.');
  },
  async setCurrentPageAsync(p) {
    currentPage = p;
  },
  createPage() {
    const p = makeNode('PAGE', 'New Page');
    p.loadAsync = async () => {};
    pages.push(p);
    return p;
  },
  async listAvailableFontsAsync() {
    return [
      { fontName: { family: 'Inter', style: 'Regular' } },
      { fontName: { family: 'Inter', style: 'Medium' } },
      { fontName: { family: 'Inter', style: 'Semi Bold' } },
      { fontName: { family: 'Inter', style: 'Bold' } },
      { fontName: { family: 'Lora', style: 'Regular' } },
      { fontName: { family: 'Lora', style: 'Medium' } },
      { fontName: { family: 'Lora', style: 'SemiBold' } },
      { fontName: { family: 'Lora', style: 'Bold' } },
      { fontName: { family: 'Lora', style: 'Italic' } }
    ];
  },
  async loadFontAsync(fn) {
    loadedFonts.add(`${fn.family}::${fn.style}`);
  },
  createFrame() { return makeNode('FRAME', 'Frame'); },
  createText() { return makeNode('TEXT', 'Text'); },
  createRectangle() { return makeNode('RECTANGLE', 'Rect'); },
  createEllipse() { return makeNode('ELLIPSE', 'Ellipse'); },
  createComponent() { return makeNode('COMPONENT', 'Component'); },
  createNodeFromSvg(svg) {
    assert.ok(svg.includes('width='), 'SVG missing width');
    assert.ok(svg.includes('height='), 'SVG missing height');
    assert.ok(svg.includes('viewBox='), 'SVG missing viewBox');
    assert.ok(!svg.includes('currentColor'), 'SVG must never contain currentColor');
    const n = makeNode('FRAME', 'SVG');
    const wm = svg.match(/width="(\d+(?:\.\d+)?)"/);
    const hm = svg.match(/height="(\d+(?:\.\d+)?)"/);
    if (wm && hm) n.resize(Number(wm[1]), Number(hm[1]));
    return n;
  },
  createImage(bytes) {
    assert.ok(bytes instanceof Uint8Array && bytes.length > 8, 'createImage requires non-empty Uint8Array');
    const isPng = bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4E && bytes[3] === 0x47;
    const isJpeg = bytes[0] === 0xFF && bytes[1] === 0xD8 && bytes[2] === 0xFF;
    assert.ok(isPng || isJpeg, 'Image bytes must have valid PNG or JPEG magic header');
    const hash = `hash_${createdImages.size + 1}`;
    createdImages.set(hash, bytes.length);
    return { hash };
  },
  viewport: {
    scrollAndZoomIntoView(nodes) {
      viewportNodes = nodes;
    }
  },
  variables: {
    async getLocalVariableCollectionsAsync() { return collections; },
    async getLocalVariablesAsync() { return createdVariables; },
    createVariableCollection(name) {
      const col = { id: `vc:${collections.length + 1}`, name, modes: [{ modeId: 'm:0', name: 'Mode 1' }], renameMode(id, n) { this.modes[0].name = n; } };
      collections.push(col);
      return col;
    },
    createVariable(name, col, type) {
      const v = { id: `v:${createdVariables.length + 1}`, name, variableCollectionId: col.id, type, values: {}, setValueForMode(m, val) { this.values[m] = val; } };
      createdVariables.push(v);
      return v;
    }
  }
};

const code = fs.readFileSync(codePath, 'utf8');
const context = vm.createContext({
  figma: figmaMock,
  __html__: uiHtml,
  setTimeout,
  clearTimeout,
  console,
  Uint8Array,
  Promise,
  Object,
  Array,
  String,
  Number,
  Math,
  parseInt,
  JSON
});

vm.runInContext(code, context);
assert.equal(typeof figmaMock.ui.onmessage, 'function', 'figma.ui.onmessage must be registered');

await figmaMock.ui.onmessage({ type: 'generate', mode: 'new_page', includeTokens: true });

assert.equal(errorMessage, null, `Unexpected plugin error: ${errorMessage}`);
assert.ok(doneMessage, 'Plugin must send done message');
assert.equal(doneMessage.stats.screens, 42);
assert.equal(doneMessage.stats.images, 21);
assert.equal(doneMessage.stats.variables, 57);
assert.equal(doneMessage.stats.components, 7);

// 3. Verify all 42 mobile screen frames (390x844) & non-overlap
const screens = currentPage.children.filter((n) => n.type === 'FRAME' && /^\d{2}\s—/.test(n.name));
assert.equal(screens.length, 42, `Expected 42 top-level screen frames, found ${screens.length}`);

for (let i = 0; i < screens.length; i++) {
  const a = screens[i];
  assert.equal(a.width, 390, `${a.name} width !== 390`);
  assert.equal(a.height, 844, `${a.name} height !== 844`);
  for (let j = i + 1; j < screens.length; j++) {
    const b = screens[j];
    const overlap = a.x < b.x + b.width && a.x + a.width > b.x && a.y < b.y + b.height && a.y + a.height > b.y;
    assert.ok(!overlap, `Frame overlap detected between ${a.name} and ${b.name}`);
  }
}

const compLib = currentPage.children.find((n) => n.name === 'LakonApp — Components');
assert.ok(compLib, 'Missing LakonApp — Components container');
assert.ok(viewportNodes.length === 42, 'scrollAndZoomIntoView must target all 42 screens');

console.log(`ALL CHECKS PASSED: ${screens.length}/42 screens (390x844), 0 overlaps, ${createdImages.size} valid images, ${createdVariables.length} variables, ${doneMessage.stats.components} components.`);
