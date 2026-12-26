import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1200,
  height: 630,
};

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        width: '100%',
        height: '100%',
        background: `linear-gradient(128deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 54%, #572900 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '60px 72px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -60,
        top: -80,
        width: 620,
        height: 620,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.3) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 690, gap: 20 } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 18 } },
        h('img', {
          src: ICON_URI,
          width: 72,
          height: 72,
          style: { borderRadius: 16, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column' } },
          h('div', { style: { display: 'flex', fontSize: 26, fontWeight: 700, color: COLORS.saffronSoft } }, 'श्रीमद् भगवद् गीता'),
          h('div', { style: { display: 'flex', fontSize: 18, color: COLORS.textMutedDark } }, 'shrimadbhagavadgita.web.app')
        )
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', fontSize: 64, fontWeight: 800, lineHeight: 1.04, color: '#fff8f5' } },
        h('div', { style: { display: 'flex' } }, 'Bhagavad Gita'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, 'Hindi, EN & AI')
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 24, color: COLORS.cream, opacity: 0.92, lineHeight: 1.38 } },
        'All 18 chapters in Sanskrit, Hindi & English with local RAG AI, voice support & offline access.'
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 12, marginTop: 4 } },
        pill('18 Chapters', { fontSize: 18, px: 18, py: 7 }),
        pill('Offline RAG AI', { fontSize: 18, px: 18, py: 7 }),
        pill('Free & Open Source', { fontSize: 18, px: 18, py: 7 })
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 330,
          height: 440,
          borderRadius: 30,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '1.5px solid rgba(255,197,149,0.28)',
          padding: 16,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 298,
        height: 408,
        style: { borderRadius: 20, objectFit: 'contain' },
      })
    )
  );
}
