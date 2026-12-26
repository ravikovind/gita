import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1280,
  height: 640,
};

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        width: '100%',
        height: '100%',
        background: `linear-gradient(135deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 55%, #4a2303 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '64px 76px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -80,
        bottom: -120,
        width: 680,
        height: 680,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.28) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    h(
      'div',
      { style: { display: 'flex', flexDirection: 'column', width: 720, gap: 22 } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 18 } },
        h('img', {
          src: ICON_URI,
          width: 72,
          height: 72,
          style: { borderRadius: 16, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        pill('ravikovind/gita  |  MIT License', { fontSize: 19, px: 18, py: 7 })
      ),
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', gap: 4 } },
        h(
          'div',
          { style: { display: 'flex', fontSize: 28, fontWeight: 700, color: COLORS.saffronSoft } },
          'श्रीमद् भगवद् गीता  •  कर्मण्येवाधिकारस्ते'
        ),
        h(
          'div',
          { style: { display: 'flex', fontSize: 66, fontWeight: 800, color: '#fff8f5', lineHeight: 1.05 } },
          'Bhagavad Gita + Local AI'
        )
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 25, color: COLORS.cream, opacity: 0.9, lineHeight: 1.38 } },
        'Open-source Flutter app with all 18 chapters, Sanskrit/Hindi/English verses, hybrid RAG, on-device LLMs, voice support & WebAssembly SEO.'
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 12, flexWrap: 'wrap', marginTop: 6 } },
        pill('Android', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        pill('Web Wasm', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        pill('Linux', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        pill('Windows', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        pill('macOS', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' }),
        pill('iOS', { fontSize: 18, px: 18, py: 7, bg: 'rgba(255,248,245,0.08)', border: 'rgba(255,197,149,0.28)', color: '#fff8f5' })
      )
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 360,
          height: 460,
          borderRadius: 32,
          backgroundColor: 'rgba(255,248,245,0.06)',
          border: '1.5px solid rgba(255,197,149,0.28)',
          padding: 18,
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 324,
        height: 424,
        style: { borderRadius: 22, objectFit: 'contain' },
      })
    )
  );
}
