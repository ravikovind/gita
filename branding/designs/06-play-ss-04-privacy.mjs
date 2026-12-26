import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1080,
  height: 1920,
  alpha: false,
};

const features = [
  { title: '100% Offline-First', desc: 'Read all 18 chapters and search verses with no internet required.' },
  { title: 'Private Local RAG AI', desc: 'Chats and cached replies stay on your device — never sent to our servers.' },
  { title: 'No Ads. No Accounts.', desc: 'Focused, peaceful reading with zero subscriptions or sign-ups.' },
  { title: 'Open Source (MIT)', desc: 'Built openly at github.com/ravikovind/gita for seekers worldwide.' },
];

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        width: '100%',
        height: '100%',
        background: `linear-gradient(160deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #4a2303 100%)`,
        fontFamily: 'Mukta',
        padding: '96px 76px 86px 76px',
        position: 'relative',
        overflow: 'hidden',
        gap: 28,
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        top: 120,
        width: 780,
        height: 780,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.26) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    // Header logo + Krishna badge
    h(
      'div',
      { style: { display: 'flex', alignItems: 'center', gap: 22 } },
      h('img', {
        src: ICON_URI,
        width: 112,
        height: 112,
        style: { borderRadius: 26, border: `2.5px solid ${COLORS.saffronSoft}` },
      }),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column' } },
        h('div', { style: { display: 'flex', fontSize: 30, fontWeight: 700, color: COLORS.saffronSoft } }, 'श्रीमद् भगवद् गीता'),
        h('div', { style: { display: 'flex', fontSize: 44, fontWeight: 800, color: '#fff8f5' } }, 'Bhagavad Gita AI')
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          marginTop: 10,
        },
      },
      h(
        'div',
        { style: { display: 'flex', fontSize: 74, fontWeight: 800, color: '#fff8f5', lineHeight: 1.08 } },
        'Free, Private &'
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 74, fontWeight: 800, color: COLORS.saffron, lineHeight: 1.08 } },
        'Open Source'
      )
    ),
    // Feature cards
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: '100%', gap: 20, marginTop: 14 } },
      ...features.map((f) =>
        h(
          'div',
          {
            style: {
              display: 'flex',
              flexDirection: 'column',
              backgroundColor: 'rgba(255,248,245,0.07)',
              border: '1.5px solid rgba(255,197,149,0.28)',
              borderRadius: 18,
              padding: '28px 34px',
              gap: 8,
            },
          },
          h('div', { style: { display: 'flex', fontSize: 32, fontWeight: 800, color: COLORS.gold } }, f.title),
          h('div', { style: { display: 'flex', fontSize: 25, color: COLORS.cream, opacity: 0.92, lineHeight: 1.35 } }, f.desc)
        )
      )
    ),
    // Footer artwork + platforms
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          width: '100%',
          marginTop: 'auto',
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '1.5px solid rgba(255,197,149,0.22)',
          borderRadius: 22,
          padding: '24px 32px',
        },
      },
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', gap: 14, width: 580 } },
        h('div', { style: { display: 'flex', fontSize: 28, fontWeight: 800, color: '#fff8f5' } }, 'Available Everywhere'),
        h(
          'div',
          { style: { display: 'flex', gap: 8 } },
          pill('Android', { fontSize: 17, px: 14, py: 6 }),
          pill('Web Wasm', { fontSize: 17, px: 14, py: 6 }),
          pill('Linux', { fontSize: 17, px: 14, py: 6 }),
          pill('Windows', { fontSize: 17, px: 14, py: 6 }),
          pill('macOS', { fontSize: 17, px: 14, py: 6 })
        ),
        h('div', { style: { display: 'flex', fontSize: 22, fontWeight: 600, color: COLORS.textMutedDark } }, 'shrimadbhagavadgita.web.app')
      ),
      h('img', {
        src: KRISHNA_URI,
        width: 220,
        height: 280,
        style: { borderRadius: 16, objectFit: 'contain' },
      })
    )
  );
}
