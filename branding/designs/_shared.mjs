import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '../..');

function loadDataUri(relPath, mime = 'image/png') {
  const full = path.join(ROOT, relPath);
  const b64 = fs.readFileSync(full).toString('base64');
  return `data:${mime};base64,${b64}`;
}

export const ICON_URI = loadDataUri('web/icons/Icon-512.png');
export const KRISHNA_URI = loadDataUri('gita/krishna.png');

export const FONTS = [
  { family: 'Mukta', weights: [400, 600, 700, 800] },
];

export const COLORS = {
  bgDark: '#1a120b',
  bgDarkMid: '#2a1b10',
  bgDarkWarm: '#3d2108',
  bgLight: '#fff8f5',
  cardLight: '#ffffff',
  cardWarm: '#fdebdf',
  cardDark: '#261a11',
  saffron: '#ff9933',
  saffronDeep: '#8f4e00',
  saffronSoft: '#ffa757',
  gold: '#ffc595',
  cream: '#f5e6d8',
  textDark: '#231a13',
  textMuted: '#6a5546',
  textMutedDark: '#dbc2b0',
  borderLight: '#e5d0c0',
  borderDark: '#4a3525',
  green: '#4f7a38',
};

export function h(type, props = {}, ...children) {
  const flat = children.flat().filter((c) => c !== null && c !== undefined && c !== false);
  const finalProps = { ...props };
  if (flat.length === 1) finalProps.children = flat[0];
  else if (flat.length > 1) finalProps.children = flat;
  return { type, props: finalProps };
}

export function pill(label, { bg = 'rgba(255,153,51,0.16)', color = COLORS.gold, border = 'rgba(255,167,87,0.35)', fontSize = 24, px = 22, py = 10 } = {}) {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: bg,
        color,
        border: `1.5px solid ${border}`,
        borderRadius: 999,
        padding: `${py}px ${px}px`,
        fontSize,
        fontWeight: 700,
        letterSpacing: 0.3,
      },
    },
    label
  );
}

export function phoneFrame(screenContent, { width = 760, height = 1320, borderColor = '#5d422d', bg = COLORS.bgLight } = {}) {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        width,
        height,
        borderRadius: 56,
        padding: 18,
        backgroundColor: '#120c08',
        border: `3px solid ${borderColor}`,
        boxShadow: '0 40px 90px rgba(0, 0, 0, 0.55)',
      },
    },
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          width: '100%',
          height: '100%',
          borderRadius: 40,
          backgroundColor: bg,
          overflow: 'hidden',
        },
      },
      // Status bar mock
      h(
        'div',
        {
          style: {
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '18px 34px 10px 34px',
            fontSize: 20,
            fontWeight: 700,
            color: bg === COLORS.bgLight ? COLORS.textDark : COLORS.cream,
          },
        },
        h('div', { style: { display: 'flex' } }, '9:41'),
        h(
          'div',
          {
            style: {
              display: 'flex',
              width: 110,
              height: 22,
              borderRadius: 99,
              backgroundColor: bg === COLORS.bgLight ? '#231a13' : '#0b0704',
            },
          }
        ),
        h('div', { style: { display: 'flex', fontSize: 18, opacity: 0.8 } }, '5G  100%')
      ),
      screenContent
    )
  );
}
