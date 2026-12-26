import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1080,
  height: 1350,
};

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'space-between',
        width: '100%',
        height: '100%',
        background: `linear-gradient(160deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #5c2b00 100%)`,
        fontFamily: 'Mukta',
        padding: '84px 72px',
        position: 'relative',
        overflow: 'hidden',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        top: 260,
        width: 780,
        height: 780,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.28) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    // Top brand header
    h(
      'div',
      { style: { display: 'flex', alignItems: 'center', gap: 20 } },
      h('img', {
        src: ICON_URI,
        width: 88,
        height: 88,
        style: { borderRadius: 20, border: `2px solid ${COLORS.saffronSoft}` },
      }),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column' } },
        h('div', { style: { display: 'flex', fontSize: 28, fontWeight: 700, color: COLORS.saffronSoft } }, 'श्रीमद् भगवद् गीता'),
        h('div', { style: { display: 'flex', fontSize: 38, fontWeight: 800, color: '#fff8f5' } }, 'Bhagavad Gita AI')
      )
    ),
    // Center artwork + quote
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          gap: 28,
        },
      },
      h(
        'div',
        {
          style: {
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            width: 440,
            height: 440,
            borderRadius: 999,
            backgroundColor: 'rgba(255,248,245,0.06)',
            border: '2px solid rgba(255,197,149,0.32)',
            padding: 28,
          },
        },
        h('img', {
          src: KRISHNA_URI,
          width: 384,
          height: 384,
          style: { objectFit: 'contain' },
        })
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 10 } },
        h(
          'div',
          { style: { display: 'flex', fontSize: 40, fontWeight: 800, color: COLORS.gold, textAlign: 'center' } },
          'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।'
        ),
        h(
          'div',
          { style: { display: 'flex', fontSize: 28, color: COLORS.cream, opacity: 0.92, textAlign: 'center' } },
          'You have the right to action alone, never to its fruits.'
        ),
        pill('BG 2.47', { fontSize: 20, px: 20, py: 7 })
      )
    ),
    // Bottom CTA & tags
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 18 } },
      h(
        'div',
        { style: { display: 'flex', gap: 12 } },
        pill('18 Chapters', { fontSize: 21, px: 20, py: 8 }),
        pill('Offline RAG AI', { fontSize: 21, px: 20, py: 8 }),
        pill('Open Source', { fontSize: 21, px: 20, py: 8 })
      ),
      h('div', { style: { display: 'flex', fontSize: 25, fontWeight: 700, color: COLORS.cream } }, 'shrimadbhagavadgita.web.app')
    )
  );
}
