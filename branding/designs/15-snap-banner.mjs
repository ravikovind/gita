import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 2160,
  height: 720,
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
        background: `linear-gradient(120deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 54%, #5c2b00 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '56px 110px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -40,
        top: -140,
        width: 920,
        height: 920,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.34) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        left: -180,
        bottom: -260,
        width: 680,
        height: 680,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.16) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 1280, gap: 24 } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 24 } },
        h('img', {
          src: ICON_URI,
          width: 96,
          height: 96,
          style: { borderRadius: 22, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column', gap: 2 } },
          h(
            'div',
            { style: { display: 'flex', fontSize: 34, fontWeight: 700, color: COLORS.saffronSoft, lineHeight: 1.1 } },
            'श्रीमद् भगवद् गीता'
          ),
          h(
            'div',
            { style: { display: 'flex', fontSize: 22, fontWeight: 500, color: 'rgba(255,248,245,0.72)' } },
            'Sanskrit • Hindi • English • On-Device AI'
          )
        )
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 92, fontWeight: 800, lineHeight: 1.02, color: '#fff8f5', gap: 22 } },
        h('div', { style: { display: 'flex' } }, 'Bhagavad Gita:'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, 'Hindi, EN & AI')
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 16, marginTop: 8 } },
        pill('18 Chapters', { fontSize: 24, px: 26, py: 10 }),
        pill('701 Shlokas', { fontSize: 24, px: 26, py: 10 }),
        pill('Offline RAG AI', { fontSize: 24, px: 26, py: 10 }),
        pill('Linux • Snap', { fontSize: 24, px: 26, py: 10 })
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 440,
          height: 560,
          borderRadius: 34,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '2px solid rgba(255,197,149,0.3)',
          padding: 18,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 400,
        height: 520,
        style: { borderRadius: 24, objectFit: 'contain' },
      })
    )
  );
}
