import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1280,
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
        background: `linear-gradient(125deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #5c2b00 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '64px 80px',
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
        width: 720,
        height: 720,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.34) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 690, gap: 22 } },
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
          { style: { display: 'flex', fontSize: 32, fontWeight: 700, color: COLORS.saffronSoft } },
          'श्रीमद् भगवद् गीता'
        )
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', fontSize: 78, fontWeight: 800, lineHeight: 1.02, color: '#fff8f5' } },
        h('div', { style: { display: 'flex' } }, 'Bhagavad Gita'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, 'Hindi, EN & AI')
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 14, marginTop: 6 } },
        pill('18 Chapters', { fontSize: 22, px: 22, py: 9 }),
        pill('Offline RAG AI', { fontSize: 22, px: 22, py: 9 }),
        pill('Android TV', { fontSize: 22, px: 22, py: 9 })
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 390,
          height: 520,
          borderRadius: 34,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '2px solid rgba(255,197,149,0.3)',
          padding: 20,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 350,
        height: 480,
        style: { borderRadius: 24, objectFit: 'contain' },
      })
    )
  );
}
