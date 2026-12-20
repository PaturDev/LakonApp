// core.js — Primitives, Fonts, Pure-JS Base64 Decoder, Icons, Tokens & Component Library

const COL = {
  canvas: '#2B2621',
  surface: '#342D26',
  surfaceElevated: '#423930',
  pill: '#383129',
  darkWell: '#26201A',
  iconWell: '#2B251F',
  mediaBase: '#1B1612',
  splashBg: '#1A1612',
  navBar: '#433A31',
  goldAvatar: '#D5B87A',
  goldFab: '#C9AC72',
  navActive: '#A59678',
  dotActive: '#D8BE8A',
  dotInactive: '#5D5245',
  jelajahBg: '#302B27',
  jelajahCard: '#494035',
  pasporBg: '#2C2620',
  pasporCream: '#EFE6D5',
  pasporBtn: '#463D33',
  kuisTab: '#9E8A63',
  kuisOption: '#94815B',
  kuisStatus: '#BEA674',
  kuisCream: '#F2E7D1',
  aiBubble: '#C9C1AE',
  googleBlue: '#3B82F6',
  goldCta: '#B89658',
  readingGold: '#B49658',
  dynastyCard: '#3B332C',
  greenOk: '#475C3E',
  redErr: '#704037',
  dialogIconBg: '#4F383A',
  dialogWarn: '#E5C483',
  dialogBorderRed: '#D99E9E',
  dialogDangerText: '#E8B8C0',
  dialogBtnText: '#231E18',
  snackAiBg: '#3E352B',
  snackBg: '#433A31',
  snackErrBg: '#5A342B',
  textPrimary: '#F3ECE0',
  textHeroSub: '#F5EFE6',
  textGoldBright: '#E0C083',
  textGoldTitle: '#E5C88F',
  textGoldSoft: '#E5D5B5',
  textGoldBadge: '#EADBC0',
  textEyebrow: '#BBA782',
  textItalic: '#CBBFA9',
  textMuted: '#B5A895',
  textCounter: '#9E9281',
  textYear: '#D4CCC0',
  textOnGold: '#26201A',
  inkDark: '#2B241D',
  inkMuted: '#5D5347',
  inkSoft: '#776B5B',
  creamText: '#F5F1E8',
  kuisGold: '#D8BF8A',
  borderSubtle: '#D6BE8E',
  borderMedia: '#E2CCA0',
  borderFab: '#E8D3A5',
  borderHelp: '#C5AE81',
  lockFab: '#3E3730'
};

const IMG_HASHES = {};
const FONTS = {
  loraRegular: null,
  loraMedium: null,
  loraSemiBold: null,
  loraBold: null,
  loraItalic: null,
  interRegular: null,
  interMedium: null,
  interSemiBold: null,
  interBold: null
};

// Pure-JS RFC4648 base64 decoder (Figma Plugin sandbox has no atob/Buffer)
const B64_LOOKUP = (() => {
  const arr = new Uint8Array(256);
  arr.fill(255);
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  for (let i = 0; i < chars.length; i++) {
    arr[chars.charCodeAt(i)] = i;
  }
  return arr;
})();

function base64ToBytes(b64) {
  let clean = String(b64).replace(/[^A-Za-z0-9+/=]/g, '');
  let len = clean.length;
  let pad = 0;
  if (len > 0 && clean[len - 1] === '=') pad++;
  if (len > 1 && clean[len - 2] === '=') pad++;
  const byteLen = ((len * 3) >> 2) - pad;
  const out = new Uint8Array(Math.max(0, byteLen));
  let p = 0;
  for (let i = 0; i < len; i += 4) {
    const c1 = B64_LOOKUP[clean.charCodeAt(i)];
    const c2 = B64_LOOKUP[clean.charCodeAt(i + 1)];
    const c3 = B64_LOOKUP[clean.charCodeAt(i + 2)];
    const c4 = B64_LOOKUP[clean.charCodeAt(i + 3)];
    const triplet = (c1 << 18) | (c2 << 12) | ((c3 === 255 ? 0 : c3) << 6) | (c4 === 255 ? 0 : c4);
    if (p < byteLen) out[p++] = (triplet >> 16) & 255;
    if (p < byteLen) out[p++] = (triplet >> 8) & 255;
    if (p < byteLen) out[p++] = triplet & 255;
  }
  return out;
}

function loadAllImages() {
  if (typeof IMAGES_B64 === 'undefined') return 0;
  let count = 0;
  const keys = Object.keys(IMAGES_B64);
  for (let i = 0; i < keys.length; i++) {
    const key = keys[i];
    const b64 = IMAGES_B64[key];
    if (!b64) continue;
    const bytes = base64ToBytes(b64);
    const img = figma.createImage(bytes);
    IMG_HASHES[key] = img.hash;
    count++;
  }
  return count;
}

async function initFonts() {
  const avail = await figma.listAvailableFontsAsync();
  const byFamily = {};
  for (let i = 0; i < avail.length; i++) {
    const fn = avail[i].fontName;
    if (!byFamily[fn.family]) byFamily[fn.family] = [];
    byFamily[fn.family].push(fn.style);
  }

  function pick(preferredFamilies, preferredStyles) {
    for (let f = 0; f < preferredFamilies.length; f++) {
      const fam = preferredFamilies[f];
      const styles = byFamily[fam];
      if (!styles || styles.length === 0) continue;
      for (let s = 0; s < preferredStyles.length; s++) {
        if (styles.indexOf(preferredStyles[s]) !== -1) {
          return { family: fam, style: preferredStyles[s] };
        }
      }
      return { family: fam, style: styles[0] };
    }
    if (avail.length > 0) return avail[0].fontName;
    return { family: 'Inter', style: 'Regular' };
  }

  FONTS.interRegular = pick(['Inter', 'Roboto', 'Arial'], ['Regular', 'Book', 'Normal']);
  FONTS.interMedium = pick(['Inter', 'Roboto', 'Arial'], ['Medium', 'Regular']);
  FONTS.interSemiBold = pick(['Inter', 'Roboto', 'Arial'], ['Semi Bold', 'SemiBold', 'Bold', 'Medium', 'Regular']);
  FONTS.interBold = pick(['Inter', 'Roboto', 'Arial'], ['Bold', 'Semi Bold', 'SemiBold', 'Regular']);

  FONTS.loraRegular = pick(['Lora', 'Georgia', 'Times New Roman', 'Inter'], ['Regular']);
  FONTS.loraMedium = pick(['Lora', 'Georgia', 'Inter'], ['Medium', 'Regular']);
  FONTS.loraSemiBold = pick(['Lora', 'Georgia', 'Inter'], ['SemiBold', 'Semi Bold', 'Bold', 'Regular']);
  FONTS.loraBold = pick(['Lora', 'Georgia', 'Inter'], ['Bold', 'SemiBold', 'Regular']);
  FONTS.loraItalic = pick(['Lora', 'Georgia', 'Inter'], ['Italic', 'Regular Italic', 'Regular']);

  const uniqueMap = {};
  const loadedList = [];
  const keys = Object.keys(FONTS);
  for (let i = 0; i < keys.length; i++) {
    const f = FONTS[keys[i]];
    const sig = f.family + '::' + f.style;
    if (!uniqueMap[sig]) {
      uniqueMap[sig] = true;
      loadedList.push(f);
    }
  }
  await Promise.all(loadedList.map((f) => figma.loadFontAsync(f)));
}

function resolveFont(family, weight) {
  const isLora = family === 'lora' || family === 'Lora';
  if (isLora) {
    if (weight === 'italic' || weight === 'Italic') return FONTS.loraItalic;
    if (weight === 'bold' || weight === 'Bold' || weight === 700) return FONTS.loraBold;
    if (weight === 'semibold' || weight === 'SemiBold' || weight === 600) return FONTS.loraSemiBold;
    if (weight === 'medium' || weight === 'Medium' || weight === 500) return FONTS.loraMedium;
    return FONTS.loraRegular;
  }
  if (weight === 'bold' || weight === 'Bold' || weight === 700) return FONTS.interBold;
  if (weight === 'semibold' || weight === 'SemiBold' || weight === 'Semi Bold' || weight === 600) return FONTS.interSemiBold;
  if (weight === 'medium' || weight === 'Medium' || weight === 500) return FONTS.interMedium;
  return FONTS.interRegular;
}

function hexToRgb(hex) {
  const clean = String(hex || '#000000').replace('#', '');
  const full = clean.length === 3
    ? clean[0] + clean[0] + clean[1] + clean[1] + clean[2] + clean[2]
    : clean.slice(0, 6);
  const num = parseInt(full, 16) || 0;
  return {
    r: ((num >> 16) & 255) / 255,
    g: ((num >> 8) & 255) / 255,
    b: (num & 255) / 255
  };
}

function solid(hex, opacity) {
  const op = opacity === undefined ? 1 : opacity;
  return [{ type: 'SOLID', color: hexToRgb(hex), opacity: op }];
}

function vGrad(stops) {
  return [{
    type: 'GRADIENT_LINEAR',
    gradientTransform: [[0, 1, 0], [-1, 0, 1]],
    gradientStops: stops.map((s) => {
      const rgb = hexToRgb(s.hex);
      return {
        position: s.pos,
        color: { r: rgb.r, g: rgb.g, b: rgb.b, a: s.a === undefined ? 1 : s.a }
      };
    })
  }];
}

function linearGrad(hexTop, hexBottom, opTop, opBottom) {
  return vGrad([
    { pos: 0, hex: hexTop, a: opTop === undefined ? 1 : opTop },
    { pos: 1, hex: hexBottom, a: opBottom === undefined ? 1 : opBottom }
  ]);
}

function imgPaint(key, scaleMode) {
  const hash = IMG_HASHES[key];
  if (!hash) return solid(COL.mediaBase);
  return [{
    type: 'IMAGE',
    imageHash: hash,
    scaleMode: scaleMode || 'FILL'
  }];
}

function mkFrame(opts) {
  const o = opts || {};
  const f = figma.createFrame();
  f.name = o.name || 'Frame';
  // CRITICAL: prevent Figma default white #FFFFFF fill
  f.fills = o.fills !== undefined ? o.fills : [];
  if (o.strokes !== undefined) f.strokes = o.strokes;
  if (o.strokeWeight !== undefined) f.strokeWeight = o.strokeWeight;
  if (o.dashPattern !== undefined) f.dashPattern = o.dashPattern;
  if (o.effects !== undefined) f.effects = o.effects;
  if (o.clipsContent !== undefined) f.clipsContent = o.clipsContent;
  if (o.opacity !== undefined) f.opacity = o.opacity;

  if (o.cornerRadius !== undefined) {
    f.cornerRadius = o.cornerRadius;
  } else {
    if (o.topLeftRadius !== undefined) f.topLeftRadius = o.topLeftRadius;
    if (o.topRightRadius !== undefined) f.topRightRadius = o.topRightRadius;
    if (o.bottomLeftRadius !== undefined) f.bottomLeftRadius = o.bottomLeftRadius;
    if (o.bottomRightRadius !== undefined) f.bottomRightRadius = o.bottomRightRadius;
  }

  if (o.w !== undefined && o.h !== undefined) {
    f.resize(Math.max(1, o.w), Math.max(1, o.h));
  } else if (o.w !== undefined) {
    f.resize(Math.max(1, o.w), Math.max(1, f.height));
  } else if (o.h !== undefined) {
    f.resize(Math.max(1, f.width), Math.max(1, o.h));
  }

  if (o.dir) {
    f.layoutMode = o.dir;
    f.primaryAxisSizingMode = o.primarySizing || 'AUTO';
    f.counterAxisSizingMode = o.counterSizing || 'AUTO';
    if (o.gap !== undefined) f.itemSpacing = o.gap;
    const p = o.pad !== undefined ? o.pad : 0;
    const px = o.px !== undefined ? o.px : p;
    const py = o.py !== undefined ? o.py : p;
    f.paddingTop = o.pt !== undefined ? o.pt : py;
    f.paddingBottom = o.pb !== undefined ? o.pb : py;
    f.paddingLeft = o.pl !== undefined ? o.pl : px;
    f.paddingRight = o.pr !== undefined ? o.pr : px;
    if (o.primaryAlign) f.primaryAxisAlignItems = o.primaryAlign;
    if (o.counterAlign) f.counterAxisAlignItems = o.counterAlign;
  }

  if (o.x !== undefined) f.x = o.x;
  if (o.y !== undefined) f.y = o.y;
  return f;
}

function addChild(parent, child, opts) {
  const o = opts || {};
  parent.appendChild(child);
  if (o.layoutPositioning !== undefined && 'layoutPositioning' in child) {
    child.layoutPositioning = o.layoutPositioning;
  }
  if (parent.layoutMode && parent.layoutMode !== 'NONE' && o.layoutPositioning !== 'ABSOLUTE') {
    if (o.hSize !== undefined && 'layoutSizingHorizontal' in child) {
      child.layoutSizingHorizontal = o.hSize;
    }
    if (o.vSize !== undefined && 'layoutSizingVertical' in child) {
      child.layoutSizingVertical = o.vSize;
    }
  }
  if (o.x !== undefined) child.x = o.x;
  if (o.y !== undefined) child.y = o.y;
  if (o.opacity !== undefined) child.opacity = o.opacity;
  return child;
}

function mkText(str, opts) {
  const o = opts || {};
  const t = figma.createText();
  const fn = resolveFont(o.font || 'inter', o.weight || 'regular');
  t.fontName = fn;
  t.fontSize = o.size || 13;
  t.fills = o.fills !== undefined ? o.fills : solid(o.color || COL.textPrimary, o.opacity === undefined ? 1 : o.opacity);
  if (o.lh) t.lineHeight = { value: o.lh, unit: 'PIXELS' };
  if (o.ls !== undefined) t.letterSpacing = { value: o.ls, unit: 'PIXELS' };
  if (o.align) t.textAlignHorizontal = o.align;
  if (o.w !== undefined) {
    t.textAutoResize = 'HEIGHT';
    t.resize(Math.max(1, o.w), 20);
  } else {
    t.textAutoResize = o.autoResize || 'WIDTH_AND_HEIGHT';
  }
  t.characters = String(str === undefined || str === null ? '' : str);
  if (o.name) t.name = o.name;
  if (o.x !== undefined) t.x = o.x;
  if (o.y !== undefined) t.y = o.y;
  return t;
}

function mkRect(w, h, opts) {
  const o = opts || {};
  const r = figma.createRectangle();
  r.name = o.name || 'Rect';
  r.resize(Math.max(1, w), Math.max(1, h));
  r.fills = o.fills !== undefined ? o.fills : solid(o.color || COL.surface, o.opacity === undefined ? 1 : o.opacity);
  if (o.strokes !== undefined) r.strokes = o.strokes;
  if (o.strokeWeight !== undefined) r.strokeWeight = o.strokeWeight;
  if (o.dashPattern !== undefined) r.dashPattern = o.dashPattern;
  if (o.cornerRadius !== undefined) {
    r.cornerRadius = o.cornerRadius;
  } else {
    if (o.topLeftRadius !== undefined) r.topLeftRadius = o.topLeftRadius;
    if (o.topRightRadius !== undefined) r.topRightRadius = o.topRightRadius;
    if (o.bottomLeftRadius !== undefined) r.bottomLeftRadius = o.bottomLeftRadius;
    if (o.bottomRightRadius !== undefined) r.bottomRightRadius = o.bottomRightRadius;
  }
  if (o.x !== undefined) r.x = o.x;
  if (o.y !== undefined) r.y = o.y;
  return r;
}

function mkEllipse(w, h, opts) {
  const o = opts || {};
  const e = figma.createEllipse();
  e.name = o.name || 'Circle';
  e.resize(Math.max(1, w), Math.max(1, h));
  e.fills = o.fills !== undefined ? o.fills : solid(o.color || COL.goldFab, o.opacity === undefined ? 1 : o.opacity);
  if (o.strokes !== undefined) e.strokes = o.strokes;
  if (o.strokeWeight !== undefined) e.strokeWeight = o.strokeWeight;
  if (o.x !== undefined) e.x = o.x;
  if (o.y !== undefined) e.y = o.y;
  return e;
}

function mkIcon(name, size, colorHex) {
  const s = size || 20;
  const c = colorHex || COL.textPrimary;
  const paths = {
    home: `<path d="M3 10.5L12 3l9 7.5V20a1 1 0 0 1-1 1h-5.5v-6h-5v6H4a1 1 0 0 1-1-1v-9.5z" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    compass: `<circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.8"/><polygon points="15.5,8.5 13.4,13.4 8.5,15.5 10.6,10.6" stroke="${c}" stroke-width="1.6" stroke-linejoin="round"/>`,
    quiz: `<circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.8"/><path d="M9.6 9.4a2.5 2.5 0 0 1 4.8.9c0 1.7-2.4 2.1-2.4 3.7" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/><circle cx="12" cy="17" r="1" fill="${c}"/>`,
    passport: `<rect x="5" y="3.5" width="14" height="17" rx="2" stroke="${c}" stroke-width="1.8"/><circle cx="12" cy="10.5" r="2.6" stroke="${c}" stroke-width="1.6"/><path d="M8.5 16.5h7" stroke="${c}" stroke-width="1.6" stroke-linecap="round"/>`,
    sparkle: `<path d="M12 2.5l2.2 6.3L20.5 11l-6.3 2.2L12 19.5l-2.2-6.3L3.5 11l6.3-2.2L12 2.5z" fill="${c}"/><path d="M18.5 3.5l.8 2.2 2.2.8-2.2.8-.8 2.2-.8-2.2-2.2-.8 2.2-.8.8-2.2z" fill="${c}"/>`,
    lock: `<rect x="5" y="10.5" width="14" height="10" rx="2.2" stroke="${c}" stroke-width="1.8"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/>`,
    search: `<circle cx="11" cy="11" r="6.8" stroke="${c}" stroke-width="1.8"/><path d="M16.2 16.2L20.5 20.5" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/>`,
    close: `<path d="M6.5 6.5l11 11M17.5 6.5l-11 11" stroke="${c}" stroke-width="2" stroke-linecap="round"/>`,
    back: `<path d="M15 5.5L8.5 12 15 18.5" stroke="${c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`,
    chevronLeft: `<path d="M15 6l-6 6 6 6" stroke="${c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`,
    chevronRight: `<path d="M9 6l6 6-6 6" stroke="${c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`,
    flame: `<path d="M12.2 3c.6 3.2-2.2 4.8-2.2 7.5 0 1.4.9 2.4 2 2.4 1.2 0 1.9-1 1.7-2.6 2.2 1.4 3.8 3.6 3.8 6a5.5 5.5 0 1 1-11 0c0-3.5 2.4-6.4 5.7-13.3z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/>`,
    map: `<path d="M3.5 6.5l5.5-2.2 6 2.2 5.5-2.2v13.2l-5.5 2.2-6-2.2-5.5 2.2V6.5z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/><path d="M9 4.3v13.2M15 6.5v13.2" stroke="${c}" stroke-width="1.5"/>`,
    expand: `<path d="M14.5 4.5h5v5M9.5 19.5h-5v-5M19.5 4.5l-5.5 5.5M4.5 19.5l5.5-5.5" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    puzzle: `<path d="M5 9h3.2a1.8 1.8 0 1 1 3.6 0H15v3.2a1.8 1.8 0 1 1 0 3.6V19H5V9z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/>`,
    book: `<path d="M4.5 5.5A2.5 2.5 0 0 1 7 3h12.5v16.5H7A2.5 2.5 0 0 0 4.5 22V5.5z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/><path d="M8.5 7.5h7M8.5 11.5h5.5" stroke="${c}" stroke-width="1.6" stroke-linecap="round"/>`,
    culture: `<path d="M4 19h16M6 19v-7h12v7M5 12l7-6 7 6M10 19v-4h4v4" stroke="${c}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>`,
    cube: `<path d="M12 3l7.8 4.5v9L12 21l-7.8-4.5v-9L12 3z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/><path d="M12 12l7.8-4.5M12 12v9M12 12L4.2 7.5" stroke="${c}" stroke-width="1.6"/>`,
    clock: `<circle cx="12" cy="12" r="8.5" stroke="${c}" stroke-width="1.8"/><path d="M12 7.5V12l3.2 2" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    refresh: `<path d="M19.5 8.5A8 8 0 0 0 5.6 6.8L4 8.5M4 4v4.5h4.5M4.5 15.5A8 8 0 0 0 18.4 17.2L20 15.5M20 20v-4.5h-4.5" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    check: `<path d="M5.5 12.5l4.2 4.2L18.5 7.8" stroke="${c}" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"/>`,
    checkCircle: `<circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.8"/><path d="M8.2 12.3l2.6 2.6 5-5.2" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    warning: `<path d="M12 3.8l8.6 15.4H3.4L12 3.8z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/><path d="M12 9.5v4.3" stroke="${c}" stroke-width="1.9" stroke-linecap="round"/><circle cx="12" cy="16.5" r="1" fill="${c}"/>`,
    star: `<path d="M12 3.3l2.6 5.4 6 .9-4.3 4.2 1 5.9-5.3-2.8-5.3 2.8 1-5.9-4.3-4.2 6-.9L12 3.3z" fill="${c}"/>`,
    trophy: `<path d="M7.5 4.5h9v5a4.5 4.5 0 0 1-9 0v-5zM7.5 6.5H4.8a1.5 1.5 0 0 0-1.3 1.7c.3 2 1.6 3.5 4 3.8M16.5 6.5h2.7a1.5 1.5 0 0 1 1.3 1.7c-.3 2-1.6 3.5-4 3.8M12 14v5M8.5 19.5h7" stroke="${c}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>`,
    share: `<circle cx="17.5" cy="5.5" r="2.2" stroke="${c}" stroke-width="1.7"/><circle cx="6.5" cy="12" r="2.2" stroke="${c}" stroke-width="1.7"/><circle cx="17.5" cy="18.5" r="2.2" stroke="${c}" stroke-width="1.7"/><path d="M8.5 10.9l7-4.2M8.5 13.1l7 4.2" stroke="${c}" stroke-width="1.7"/>`,
    settings: `<circle cx="12" cy="12" r="3" stroke="${c}" stroke-width="1.8"/><path d="M12 3.5v2M12 18.5v2M3.5 12h2M18.5 12h2M5.9 5.9l1.4 1.4M16.7 16.7l1.4 1.4M18.1 5.9l-1.4 1.4M7.3 16.7l-1.4 1.4" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/>`,
    edit: `<path d="M4.5 19.5h4l10.2-10.2a1.8 1.8 0 0 0 0-2.5l-1.5-1.5a1.8 1.8 0 0 0-2.5 0L4.5 15.5v4z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/>`,
    trash: `<path d="M4.5 7h15M9 7V4.8h6V7M7.2 7l.8 12.5h8l.8-12.5" stroke="${c}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>`,
    send: `<path d="M4 11.5L20 4l-4.2 16-3.8-5.5L4 11.5z" stroke="${c}" stroke-width="1.8" stroke-linejoin="round"/><path d="M20 4l-8 10.5" stroke="${c}" stroke-width="1.6"/>`,
    help: `<circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.7"/><path d="M9.7 9.4a2.4 2.4 0 0 1 4.6.8c0 1.6-2.3 2-2.3 3.5" stroke="${c}" stroke-width="1.7" stroke-linecap="round"/><circle cx="12" cy="16.8" r="1" fill="${c}"/>`,
    google: `<circle cx="12" cy="12" r="8.5" stroke="${c}" stroke-width="2"/><path d="M12 12h7.8" stroke="${c}" stroke-width="2" stroke-linecap="round"/>`,
    doc: `<path d="M6.5 3.5h7.5l4 4v13H6.5v-17z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/><path d="M9.5 11.5h5M9.5 15h4" stroke="${c}" stroke-width="1.7" stroke-linecap="round"/>`,
    temple: `<path d="M4 20h16M6 20v-4h12v4M7.5 16v-4.5h9V16M9 11.5V8h6v3.5M12 4.5L14 8h-4l2-3.5z" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/>`,
    copy: `<rect x="8.5" y="8.5" width="10.5" height="11" rx="1.8" stroke="${c}" stroke-width="1.7"/><path d="M15.5 8.5V6.2A1.7 1.7 0 0 0 13.8 4.5H6.2A1.7 1.7 0 0 0 4.5 6.2v8.6a1.7 1.7 0 0 0 1.7 1.7h2.3" stroke="${c}" stroke-width="1.7"/>`,
    logout: `<path d="M10 4.5H5.8A1.8 1.8 0 0 0 4 6.3v11.4a1.8 1.8 0 0 0 1.8 1.8H10M15 16l4.5-4L15 8M19.5 12H9" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    link: `<path d="M10 13.5a4 4 0 0 0 5.6.3l2.5-2.5a4 4 0 1 0-5.6-5.6L11 7.2M14 10.5a4 4 0 0 0-5.6-.3l-2.5 2.5a4 4 0 1 0 5.6 5.6l1.5-1.5" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/>`,
    history: `<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3L4.5 9M4.5 4.5V9H9" stroke="${c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><path d="M12 8.2V12l2.6 1.6" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/>`,
    award: `<circle cx="12" cy="9.5" r="5" stroke="${c}" stroke-width="1.8"/><path d="M9.2 13.8L8 20.5l4-2.1 4 2.1-1.2-6.7" stroke="${c}" stroke-width="1.7" stroke-linejoin="round"/>`,
    info: `<circle cx="12" cy="12" r="9" stroke="${c}" stroke-width="1.8"/><path d="M12 11v5" stroke="${c}" stroke-width="1.8" stroke-linecap="round"/><circle cx="12" cy="7.8" r="1" fill="${c}"/>`
  };
  const body = paths[name] || paths.sparkle;
  const svg = `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">${body}</svg>`;
  const node = figma.createNodeFromSvg(svg);
  node.name = 'icon/' + name;
  return node;
}

function addSectionHeader(page, title, x, y) {
  const txt = mkText(title, {
    font: 'lora',
    weight: 'semibold',
    size: 24,
    lh: 30,
    color: COL.textGoldTitle,
    x,
    y,
    name: 'Section — ' + title
  });
  page.appendChild(txt);
  return txt;
}

function addStatusBar(screen, isDarkBg) {
  const textCol = isDarkBg === false ? COL.inkDark : COL.textPrimary;
  const bar = mkFrame({
    name: 'StatusBar',
    w: 390,
    h: 44,
    x: 0,
    y: 0,
    fills: []
  });
  screen.appendChild(bar);
  const timeTxt = mkText('9:41', {
    font: 'inter',
    weight: 'semibold',
    size: 13.5,
    color: textCol,
    x: 24,
    y: 14
  });
  bar.appendChild(timeTxt);

  // Signal bars + battery indicator using pure rects
  for (let i = 0; i < 4; i++) {
    const bh = 4 + i * 2;
    bar.appendChild(mkRect(2.5, bh, {
      color: textCol,
      cornerRadius: 1,
      x: 318 + i * 4,
      y: 23 - bh
    }));
  }
  const batOutline = mkFrame({
    name: 'Battery',
    w: 22,
    h: 11,
    x: 342,
    y: 15,
    cornerRadius: 3,
    strokes: solid(textCol, 0.7),
    strokeWeight: 1
  });
  batOutline.appendChild(mkRect(16, 7, { color: textCol, cornerRadius: 1.5, x: 2, y: 2 }));
  bar.appendChild(batOutline);
  return bar;
}

function mkScreen(page, labelText, x, y, bgHex, isDark) {
  const caption = mkText(labelText, {
    font: 'inter',
    weight: 'semibold',
    size: 13,
    color: COL.textGoldSoft,
    x,
    y: y - 28,
    name: 'Label — ' + labelText
  });
  page.appendChild(caption);

  const screen = mkFrame({
    name: labelText,
    w: 390,
    h: 844,
    x,
    y,
    clipsContent: true,
    fills: solid(bgHex || COL.canvas)
  });
  page.appendChild(screen);
  addStatusBar(screen, isDark !== false);
  return screen;
}

function addBottomNav(screen, activeTab, aiLocked) {
  const nav = mkFrame({
    name: 'BottomNavigationBar',
    w: 390,
    h: 82,
    x: 0,
    y: 762,
    topLeftRadius: 22,
    topRightRadius: 22,
    fills: solid(COL.navBar),
    strokes: solid(COL.borderSubtle, 0.16),
    strokeWeight: 1
  });
  screen.appendChild(nav);

  const tabs = [
    { key: 'beranda', label: 'Beranda', icon: 'home', x: 20 },
    { key: 'jelajah', label: 'Jelajah', icon: 'compass', x: 96 },
    { key: 'kuis', label: 'Kuis', icon: 'quiz', x: 242 },
    { key: 'profil', label: 'Profil', icon: 'passport', x: 318 }
  ];

  for (let i = 0; i < tabs.length; i++) {
    const t = tabs[i];
    const isAct = t.key === activeTab;
    const col = isAct ? COL.goldAvatar : COL.textCounter;
    const item = mkFrame({
      name: 'Tab/' + t.label,
      dir: 'VERTICAL',
      w: 56,
      h: 48,
      x: t.x,
      y: 12,
      gap: 4,
      primarySizing: 'FIXED',
      counterSizing: 'FIXED',
      primaryAlign: 'CENTER',
      counterAlign: 'CENTER'
    });
    nav.appendChild(item);
    addChild(item, mkIcon(t.icon, 20, col));
    addChild(item, mkText(t.label, {
      font: 'inter',
      weight: isAct ? 'semibold' : 'medium',
      size: 10.5,
      color: col
    }));
  }

  // Home indicator pill
  nav.appendChild(mkRect(118, 4, {
    color: COL.textPrimary,
    opacity: 0.25,
    cornerRadius: 2,
    x: 136,
    y: 71
  }));

  // Floating centered AI button
  const fabBg = aiLocked ? COL.lockFab : COL.goldFab;
  const fabBorder = aiLocked ? solid(COL.borderSubtle, 0.28) : solid(COL.borderFab, 0.9);
  const fab = mkFrame({
    name: aiLocked ? 'FloatingAIButton (Locked)' : 'FloatingAIButton (Active)',
    w: 60,
    h: 60,
    x: 165,
    y: 736,
    cornerRadius: 30,
    fills: solid(fabBg),
    strokes: fabBorder,
    strokeWeight: 1.5,
    effects: [{
      type: 'DROP_SHADOW',
      color: { r: 0, g: 0, b: 0, a: 0.35 },
      offset: { x: 0, y: 6 },
      radius: 14,
      visible: true,
      blendMode: 'NORMAL'
    }]
  });
  screen.appendChild(fab);
  const sp = mkIcon('sparkle', 26, aiLocked ? COL.textMuted : COL.textOnGold);
  sp.x = 17;
  sp.y = 17;
  fab.appendChild(sp);

  if (aiLocked) {
    const lockDot = mkFrame({
      name: 'LockBadge',
      w: 20,
      h: 20,
      x: 40,
      y: 38,
      cornerRadius: 10,
      fills: solid(COL.darkWell),
      strokes: solid(COL.textGoldBright, 0.55),
      strokeWeight: 1
    });
    const lk = mkIcon('lock', 11, COL.textGoldBright);
    lk.x = 4.5;
    lk.y = 4.5;
    lockDot.appendChild(lk);
    fab.appendChild(lockDot);
  }
  return nav;
}

function addTopHeader(parent, title, progressText, rightIcon) {
  const row = mkFrame({
    name: 'TopHeader',
    dir: 'HORIZONTAL',
    h: 44,
    primarySizing: 'FIXED',
    counterSizing: 'FIXED',
    primaryAlign: 'SPACE_BETWEEN',
    counterAlign: 'CENTER'
  });
  addChild(parent, row, { hSize: 'FILL' });
  addChild(row, mkText(title, {
    font: 'lora',
    weight: 'semibold',
    size: 24,
    color: COL.textPrimary
  }));

  if (rightIcon) {
    const iconBtn = mkFrame({
      name: 'RightAction',
      dir: 'HORIZONTAL',
      w: 34,
      h: 34,
      cornerRadius: 17,
      fills: solid(COL.pill),
      strokes: solid(rightIcon === 'help' ? COL.borderHelp : COL.borderSubtle, 0.5),
      strokeWeight: 1,
      primarySizing: 'FIXED',
      counterSizing: 'FIXED',
      primaryAlign: 'CENTER',
      counterAlign: 'CENTER'
    });
    addChild(row, iconBtn);
    addChild(iconBtn, mkIcon(rightIcon, 17, COL.textGoldSoft));
  } else {
    const pill = mkFrame({
      name: 'TopProfilePill',
      dir: 'HORIZONTAL',
      gap: 7,
      px: 10,
      py: 5,
      cornerRadius: 20,
      fills: solid(COL.pill),
      strokes: solid(COL.borderSubtle, 0.25),
      strokeWeight: 1,
      counterAlign: 'CENTER'
    });
    addChild(row, pill);
    const av = mkFrame({
      dir: 'HORIZONTAL',
      w: 22,
      h: 22,
      cornerRadius: 11,
      fills: solid(COL.goldAvatar),
      primarySizing: 'FIXED',
      counterSizing: 'FIXED',
      primaryAlign: 'CENTER',
      counterAlign: 'CENTER'
    });
    addChild(pill, av);
    addChild(av, mkText('P', { font: 'inter', weight: 'bold', size: 11, color: COL.textOnGold }));
    addChild(pill, mkText(progressText || '0/9', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldBadge }));
  }
  return row;
}

function addSubHeaderBar(parent, title, badgeText) {
  const bar = mkFrame({
    name: 'SubHeader',
    dir: 'HORIZONTAL',
    h: 44,
    primarySizing: 'FIXED',
    counterSizing: 'FIXED',
    primaryAlign: 'SPACE_BETWEEN',
    counterAlign: 'CENTER'
  });
  addChild(parent, bar, { hSize: 'FILL' });

  const left = mkFrame({ dir: 'HORIZONTAL', gap: 10, counterAlign: 'CENTER' });
  addChild(bar, left);
  const backBtn = mkFrame({
    dir: 'HORIZONTAL',
    w: 34,
    h: 34,
    cornerRadius: 17,
    fills: solid(COL.pill),
    strokes: solid(COL.borderSubtle, 0.28),
    strokeWeight: 1,
    primarySizing: 'FIXED',
    counterSizing: 'FIXED',
    primaryAlign: 'CENTER',
    counterAlign: 'CENTER'
  });
  addChild(left, backBtn);
  addChild(backBtn, mkIcon('back', 18, COL.textPrimary));
  addChild(left, mkText(title, { font: 'lora', weight: 'semibold', size: 18, color: COL.textPrimary }));

  if (badgeText) {
    const b = mkFrame({
      dir: 'HORIZONTAL',
      px: 10,
      py: 5,
      cornerRadius: 14,
      fills: solid(COL.pill),
      strokes: solid(COL.borderSubtle, 0.3),
      strokeWeight: 1,
      counterAlign: 'CENTER'
    });
    addChild(bar, b);
    addChild(b, mkText(badgeText, { font: 'inter', weight: 'semibold', size: 11.5, color: COL.textGoldBright }));
  }
  return bar;
}

function findByName(root, name) {
  if (!root) return null;
  if (root.name === name) return root;
  if (!root.children) return null;
  for (let i = 0; i < root.children.length; i++) {
    const found = findByName(root.children[i], name);
    if (found) return found;
  }
  return null;
}

function cloneScreenBase(sourceFrame, newName, x, y, page) {
  const caption = mkText(newName, {
    font: 'inter',
    weight: 'semibold',
    size: 13,
    color: COL.textGoldSoft,
    x,
    y: y - 28,
    name: 'Label — ' + newName
  });
  page.appendChild(caption);

  const cloned = sourceFrame.clone();
  cloned.name = newName;
  cloned.x = x;
  cloned.y = y;
  page.appendChild(cloned);
  return cloned;
}

// 57 Color Tokens synced into Figma Local Variables
const TOKEN_DEFS = [
  ['bg/canvas', '#2B2621'],
  ['bg/surface', '#342D26'],
  ['bg/surface-elevated', '#423930'],
  ['bg/pill', '#383129'],
  ['bg/dark-well', '#26201A'],
  ['bg/icon-well', '#2B251F'],
  ['bg/media-base', '#1B1612'],
  ['bg/splash', '#1A1612'],
  ['bg/nav-bar', '#433A31'],
  ['bg/jelajah', '#302B27'],
  ['bg/jelajah-card', '#494035'],
  ['bg/paspor-page', '#2C2620'],
  ['bg/paspor-cream', '#EFE6D5'],
  ['bg/paspor-btn', '#463D33'],
  ['bg/kuis-tab', '#9E8A63'],
  ['bg/kuis-option', '#94815B'],
  ['bg/kuis-status', '#BEA674'],
  ['bg/kuis-cream', '#F2E7D1'],
  ['bg/ai-bubble', '#C9C1AE'],
  ['bg/dynasty-card', '#3B332C'],
  ['bg/snack-ai', '#3E352B'],
  ['bg/snack-neutral', '#433A31'],
  ['bg/snack-error', '#5A342B'],
  ['bg/dialog-icon-well', '#4F383A'],
  ['bg/fab-locked', '#3E3730'],
  ['accent/gold-avatar', '#D5B87A'],
  ['accent/gold-fab', '#C9AC72'],
  ['accent/nav-active', '#A59678'],
  ['accent/dot-active', '#D8BE8A'],
  ['accent/dot-inactive', '#5D5245'],
  ['accent/google-blue', '#3B82F6'],
  ['accent/gold-cta', '#B89658'],
  ['accent/reading-bar', '#B49658'],
  ['accent/doc-green', '#17A368'],
  ['accent/temple-orange', '#B85E19'],
  ['accent/star-amber', '#E08B44'],
  ['accent/star-gold', '#D99526'],
  ['status/correct-green', '#475C3E'],
  ['status/wrong-red', '#704037'],
  ['text/primary', '#F3ECE0'],
  ['text/hero-sub', '#F5EFE6'],
  ['text/gold-bright', '#E0C083'],
  ['text/gold-title', '#E5C88F'],
  ['text/gold-soft', '#E5D5B5'],
  ['text/gold-badge', '#EADBC0'],
  ['text/eyebrow', '#BBA782'],
  ['text/italic', '#CBBFA9'],
  ['text/muted', '#B5A895'],
  ['text/counter', '#9E9281'],
  ['text/year', '#D4CCC0'],
  ['text/on-gold', '#26201A'],
  ['text/ink-dark', '#2B241D'],
  ['text/ink-muted', '#5D5347'],
  ['text/ink-soft', '#776B5B'],
  ['text/cream', '#F5F1E8'],
  ['text/kuis-gold', '#D8BF8A'],
  ['border/gold-subtle', '#D6BE8E']
];

async function ensureTokens() {
  try {
    if (!figma.variables || !figma.variables.getLocalVariableCollectionsAsync) {
      return 0;
    }
    const cols = await figma.variables.getLocalVariableCollectionsAsync();
    let col = cols.find((c) => c.name === 'LakonApp Tokens');
    if (!col) {
      col = figma.variables.createVariableCollection('LakonApp Tokens');
      if (col.modes && col.modes.length > 0) {
        col.renameMode(col.modes[0].modeId, 'Dark Heritage');
      }
    }
    const modeId = col.modes[0].modeId;
    const existingVars = await figma.variables.getLocalVariablesAsync('COLOR');
    const byName = {};
    for (let i = 0; i < existingVars.length; i++) {
      const v = existingVars[i];
      if (v.variableCollectionId === col.id) byName[v.name] = v;
    }

    for (let i = 0; i < TOKEN_DEFS.length; i++) {
      const name = TOKEN_DEFS[i][0];
      const hex = TOKEN_DEFS[i][1];
      let v = byName[name];
      if (!v) {
        v = figma.variables.createVariable(name, col, 'COLOR');
      }
      const rgb = hexToRgb(hex);
      v.setValueForMode(modeId, { r: rgb.r, g: rgb.g, b: rgb.b, a: 1 });
    }
    return TOKEN_DEFS.length;
  } catch (err) {
    return 0;
  }
}

function buildComponentLibrary(page, x, y) {
  addSectionHeader(page, 'Row 5 — Reusable Components (LakonApp — Components)', x, y - 48);

  const lib = mkFrame({
    name: 'LakonApp — Components',
    dir: 'VERTICAL',
    w: 1120,
    x,
    y,
    pad: 28,
    gap: 22,
    cornerRadius: 20,
    fills: solid(COL.surface),
    strokes: solid(COL.borderSubtle, 0.3),
    strokeWeight: 1,
    primarySizing: 'AUTO',
    counterSizing: 'FIXED'
  });
  page.appendChild(lib);

  addChild(lib, mkText('LakonApp — Core UI Components (7)', {
    font: 'lora',
    weight: 'semibold',
    size: 20,
    color: COL.textGoldTitle
  }));

  const grid = mkFrame({
    name: 'ComponentsGrid',
    dir: 'HORIZONTAL',
    gap: 24,
    counterAlign: 'MIN'
  });
  addChild(lib, grid, { hSize: 'FILL' });

  function wrapComp(name, w, h, buildFn) {
    const comp = figma.createComponent();
    comp.name = name;
    comp.fills = [];
    comp.resize(w, h);
    buildFn(comp);
    grid.appendChild(comp);
    return comp;
  }

  // 1. Top Profile Pill
  wrapComp('Top Profile Pill', 88, 34, (comp) => {
    const pill = mkFrame({
      dir: 'HORIZONTAL', w: 88, h: 34, gap: 7, px: 10, py: 5,
      cornerRadius: 20, fills: solid(COL.pill),
      strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', counterAlign: 'CENTER'
    });
    comp.appendChild(pill);
    const av = mkFrame({ dir: 'HORIZONTAL', w: 22, h: 22, cornerRadius: 11, fills: solid(COL.goldAvatar), primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(pill, av);
    addChild(av, mkText('P', { font: 'inter', weight: 'bold', size: 11, color: COL.textOnGold }));
    addChild(pill, mkText('0/9', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldBadge }));
  });

  // 2. Carousel Arrow Button
  wrapComp('Carousel Arrow Button', 34, 34, (comp) => {
    const b = mkFrame({
      dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17,
      fills: solid(COL.darkWell, 0.78), strokes: solid(COL.borderSubtle, 0.45), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    comp.appendChild(b);
    addChild(b, mkIcon('chevronRight', 16, COL.textGoldSoft));
  });

  // 3. Editorial Feature Card
  wrapComp('Editorial Feature Card', 162, 108, (comp) => {
    const card = mkFrame({
      dir: 'VERTICAL', w: 162, h: 108, pad: 14, gap: 8,
      cornerRadius: 16, fills: solid(COL.surfaceElevated),
      strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN'
    });
    comp.appendChild(card);
    addChild(card, mkIcon('culture', 20, COL.textGoldBright));
    addChild(card, mkText('Budaya', { font: 'lora', weight: 'semibold', size: 16, color: COL.textPrimary }));
    addChild(card, mkText('Baca sekarang ›', { font: 'inter', weight: 'medium', size: 11.5, color: COL.textGoldSoft }));
  });

  // 4. Floating AI Button
  wrapComp('Floating AI Button', 60, 60, (comp) => {
    const b = mkFrame({
      dir: 'HORIZONTAL', w: 60, h: 60, cornerRadius: 30,
      fills: solid(COL.goldFab), strokes: solid(COL.borderFab, 0.9), strokeWeight: 1.5,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    comp.appendChild(b);
    addChild(b, mkIcon('sparkle', 24, COL.textOnGold));
  });

  // 5. Paspor Number Circle
  wrapComp('Paspor Number Circle', 36, 36, (comp) => {
    const b = mkFrame({
      dir: 'HORIZONTAL', w: 36, h: 36, cornerRadius: 18,
      fills: solid(COL.pasporBtn), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    comp.appendChild(b);
    addChild(b, mkText('01', { font: 'inter', weight: 'bold', size: 13, color: COL.textGoldBright }));
  });

  // Row 2 inside Component Library for wide components (6 & 7)
  const wideRow = mkFrame({ name: 'WideComponents', dir: 'HORIZONTAL', gap: 24, counterAlign: 'MIN' });
  addChild(lib, wideRow, { hSize: 'FILL' });

  const cNav = figma.createComponent();
  cNav.name = 'Bottom Navigation Bar';
  cNav.fills = [];
  cNav.resize(390, 82);
  addBottomNav(cNav, 'beranda', false);
  wideRow.appendChild(cNav);

  const cSub = figma.createComponent();
  cSub.name = 'Paspor SubScreen Header';
  cSub.fills = [];
  cSub.resize(350, 62);
  const subInner = mkFrame({
    dir: 'VERTICAL', w: 350, h: 62, gap: 4,
    primarySizing: 'FIXED', counterSizing: 'FIXED'
  });
  cSub.appendChild(subInner);
  addChild(subInner, mkText('PENCAPAIAN · PROGRES BELAJAR', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.8, color: COL.textEyebrow }));
  addSubHeaderBar(subInner, 'Pencapaian');
  wideRow.appendChild(cSub);

  return 7;
}
