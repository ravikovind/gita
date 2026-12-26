import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1200,
  height: 675,
};

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        width: '100%',
        height: '100%',
        background: `linear-gradient(135deg, #120c08 0%, ${COLORS.bgDarkMid} 52%, #5c2b00 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '64px 72px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -50,
        bottom: -90,
        width: 650,
        height: 650,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.3) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 690, gap: 22 } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 16 } },
        h('img', {
          src: ICON_URI,
          width: 66,
          height: 66,
          style: { borderRadius: 14, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        pill('NOW WITH OFFLINE RAG AI', { fontSize: 18, px: 18, py: 7 })
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', fontSize: 64, fontWeight: 800, lineHeight: 1.05, color: '#fff8f5' } },
        h('div', { style: { display: 'flex' } }, 'Ask the Bhagavad Gita.'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, '100% On-Device.')
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 25, color: COLORS.cream, opacity: 0.9, lineHeight: 1.4 } },
        'All 18 chapters in Sanskrit, Hindi & English with local RAG search, voice input, read aloud & zero ads.'
      ),
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 14, marginTop: 4 } },
        pill('Free & Open Source (MIT)', { fontSize: 18, px: 18, py: 8, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        h('div', { style: { display: 'flex', fontSize: 21, fontWeight: 700, color: COLORS.gold } }, 'github.com/ravikovind/gita')
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 340,
          height: 460,
          borderRadius: 30,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '1.5px solid rgba(255,197,149,0.28)',
          padding: 16,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 308,
        height: 428,
        style: { borderRadius: 20, objectFit: 'contain' },
      })
    )
  );
}
