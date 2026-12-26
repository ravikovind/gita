import { COLORS, FONTS, ICON_URI, KRISHNA_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1024,
  height: 500,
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
        background: `linear-gradient(125deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #532700 100%)`,
        fontFamily: 'Mukta',
        position: 'relative',
        overflow: 'hidden',
        padding: '44px 56px',
        alignItems: 'center',
        justifyContent: 'space-between',
      },
    },
    // Soft saffron radial glow behind Krishna artwork
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        right: -40,
        top: -60,
        width: 560,
        height: 560,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.34) 0%, rgba(255,153,51,0.0) 70%)',
      },
    }),
    // Left brand content
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          width: 600,
          gap: 16,
        },
      },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 16 } },
        h('img', {
          src: ICON_URI,
          width: 68,
          height: 68,
          style: { borderRadius: 16, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column' } },
          h(
            'div',
            { style: { display: 'flex', fontSize: 22, fontWeight: 700, color: COLORS.saffronSoft } },
            'श्रीमद् भगवद् गीता'
          ),
          h(
            'div',
            { style: { display: 'flex', fontSize: 16, fontWeight: 600, color: COLORS.textMutedDark } },
            'Offline-First  |  Open Source'
          )
        )
      ),
      h(
        'div',
        {
          style: {
            display: 'flex',
            flexDirection: 'column',
            fontSize: 54,
            fontWeight: 800,
            lineHeight: 1.05,
            color: '#fff8f5',
          },
        },
        h('div', { style: { display: 'flex' } }, 'Bhagavad Gita'),
        h('div', { style: { display: 'flex', color: COLORS.saffron } }, 'Hindi, EN & AI')
      ),
      h(
        'div',
        {
          style: {
            display: 'flex',
            fontSize: 21,
            fontWeight: 400,
            color: COLORS.cream,
            opacity: 0.9,
            lineHeight: 1.35,
          },
        },
        'All 18 chapters with Sanskrit shlokas, translations, voice support & private on-device RAG AI.'
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 10, marginTop: 4 } },
        pill('18 Chapters', { fontSize: 16, px: 16, py: 6 }),
        pill('Local RAG AI', { fontSize: 16, px: 16, py: 6 }),
        pill('Voice & TTS', { fontSize: 16, px: 16, py: 6 })
      )
    ),
    // Right Krishna portrait card
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          width: 310,
          height: 390,
          borderRadius: 28,
          backgroundColor: 'rgba(255, 248, 245, 0.06)',
          border: '1.5px solid rgba(255, 197, 149, 0.3)',
          padding: 16,
          overflow: 'hidden',
        },
      },
      h('img', {
        src: KRISHNA_URI,
        width: 278,
        height: 358,
        style: { borderRadius: 20, objectFit: 'contain' },
      })
    )
  );
}
