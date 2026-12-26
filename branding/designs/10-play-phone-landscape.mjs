import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1920,
  height: 1080,
  alpha: false,
};

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        width: '100%',
        height: '100%',
        background: `linear-gradient(125deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #572900 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '90px 110px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -60,
        top: -100,
        width: 1080,
        height: 1080,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.3) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    // Left copy
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 960, gap: 30 } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 26 } },
        h('img', {
          src: ICON_URI,
          width: 112,
          height: 112,
          style: { borderRadius: 26, border: `2.5px solid ${COLORS.saffronSoft}` },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column' } },
          h('div', { style: { display: 'flex', fontSize: 38, fontWeight: 700, color: COLORS.saffronSoft } }, 'श्रीमद् भगवद् गीता'),
          h('div', { style: { display: 'flex', fontSize: 26, color: COLORS.textMutedDark } }, 'Offline-First  •  Free  •  Open Source (MIT)')
        )
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', fontSize: 104, fontWeight: 800, lineHeight: 1.03, color: '#fff8f5' } },
        h('div', { style: { display: 'flex' } }, 'Bhagavad Gita'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, 'Hindi, EN & AI')
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 38, color: COLORS.cream, opacity: 0.92, lineHeight: 1.4 } },
        'Explore all 18 chapters in Sanskrit, Hindi & English with local-first RAG AI, voice input, read aloud & zero ads.'
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 18, marginTop: 8 } },
        pill('18 Chapters', { fontSize: 28, px: 28, py: 12 }),
        pill('Local RAG AI', { fontSize: 28, px: 28, py: 12 }),
        pill('Voice & TTS', { fontSize: 28, px: 28, py: 12 })
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 28, fontWeight: 600, color: COLORS.gold, marginTop: 6 } },
        'shrimadbhagavadgita.web.app   •   github.com/ravikovind/gita'
      )
    ),
    // Right Krishna showcase
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 610,
          height: 800,
          borderRadius: 48,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '2px solid rgba(255,197,149,0.3)',
          padding: 32,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 546,
        height: 736,
        style: { borderRadius: 32, objectFit: 'contain' },
      })
    )
  );
}
