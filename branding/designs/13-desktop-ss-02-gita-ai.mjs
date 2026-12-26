import { COLORS, FONTS, ICON_URI, h, pill } from './_shared.mjs';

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
        flexDirection: 'column',
        width: '100%',
        height: '100%',
        background: `linear-gradient(135deg, #120c08 0%, ${COLORS.bgDarkMid} 54%, #5a2a00 100%)`,
        fontFamily: 'Mukta',
        padding: '64px 86px',
        gap: 36,
      },
    },
    h(
      'div',
      { style: { display: 'flex', alignItems: 'center', justifyContent: 'space-between' } },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 22 } },
        h('img', {
          src: ICON_URI,
          width: 72,
          height: 72,
          style: { borderRadius: 16, border: `2px solid ${COLORS.saffronSoft}` },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column' } },
          h('div', { style: { display: 'flex', fontSize: 44, fontWeight: 800, color: '#fff8f5' } }, 'Ask Gita AI — Local-First RAG'),
          h('div', { style: { display: 'flex', fontSize: 24, color: COLORS.textMutedDark } }, 'Private, offline-capable answers grounded in original Bhagavad Gita shlokas')
        )
      ),
      pill('100% On-Device  •  Private', {
        bg: 'rgba(79,122,56,0.28)',
        color: '#a9df89',
        border: 'rgba(169,223,137,0.45)',
        fontSize: 22,
        px: 24,
        py: 10,
      })
    ),
    // Split wide desktop window
    h(
      'div',
      {
        style: {
          display: 'flex',
          flex: 1,
          backgroundColor: COLORS.bgDark,
          borderRadius: 28,
          border: `3px solid ${COLORS.borderDark}`,
          overflow: 'hidden',
          boxShadow: '0 32px 80px rgba(0,0,0,0.55)',
        },
      },
      // Sidebar chat history
      h(
        'div',
        {
          style: {
            display: 'flex',
            flexDirection: 'column',
            width: 460,
            backgroundColor: '#21160e',
            borderRight: `2px solid ${COLORS.borderDark}`,
            padding: '32px 28px',
            gap: 18,
          },
        },
        h('div', { style: { display: 'flex', fontSize: 24, fontWeight: 800, color: COLORS.gold } }, 'CONVERSATIONS'),
        ...[
          { t: 'Staying calm under stress', ref: 'BG 2.47, 2.48', active: true },
          { t: 'Meaning of Karma Yoga', ref: 'BG 3.19, 5.2', active: false },
          { t: 'Controlling a restless mind', ref: 'BG 6.26, 6.35', active: false },
          { t: 'True devotion & surrender', ref: 'BG 12.13, 18.66', active: false },
        ].map((item) =>
          h(
            'div',
            {
              style: {
                display: 'flex',
                flexDirection: 'column',
                backgroundColor: item.active ? '#3c2412' : 'rgba(255,248,245,0.04)',
                border: `1.5px solid ${item.active ? COLORS.saffron : COLORS.borderDark}`,
                borderRadius: 12,
                padding: '20px 22px',
                gap: 6,
              },
            },
            h('div', { style: { display: 'flex', fontSize: 24, fontWeight: 700, color: '#fff8f5' } }, item.t),
            h('div', { style: { display: 'flex', fontSize: 18, color: COLORS.textMutedDark } }, item.ref)
          )
        )
      ),
      // Main conversation view
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', flex: 1, padding: '38px 46px', gap: 24 } },
        h(
          'div',
          { style: { display: 'flex', justifyContent: 'flex-end' } },
          h(
            'div',
            {
              style: {
                display: 'flex',
                backgroundColor: '#5c3108',
                color: '#fff8f5',
                borderRadius: 14,
                padding: '20px 28px',
                fontSize: 27,
                fontWeight: 600,
              },
            },
            'How do I stay calm when results are out of my control?'
          )
        ),
        h(
          'div',
          {
            style: {
              display: 'flex',
              flexDirection: 'column',
              backgroundColor: COLORS.cardDark,
              borderRadius: 12,
              border: `1.5px solid ${COLORS.borderDark}`,
              padding: '18px 24px',
              gap: 6,
            },
          },
          h('div', { style: { display: 'flex', fontSize: 20, fontWeight: 700, color: COLORS.saffronSoft } }, 'search_gita(topK: 4)  •  7ms  :  BG 2.47, BG 2.48, BG 2.14, BG 5.10')
        ),
        h(
          'div',
          {
            style: {
              display: 'flex',
              flexDirection: 'column',
              backgroundColor: '#2c1e14',
              borderRadius: 16,
              border: `1.5px solid ${COLORS.borderDark}`,
              padding: '28px 34px',
              gap: 20,
            },
          },
          h(
            'div',
            { style: { display: 'flex', fontSize: 27, color: COLORS.cream, lineHeight: 1.48 } },
            'Lord Krishna teaches Nishkama Karma: dedicate yourself fully to your duty with steady effort, without allowing anxiety over outcomes to disturb your inner peace.'
          ),
          h(
            'div',
            {
              style: {
                display: 'flex',
                flexDirection: 'column',
                backgroundColor: '#1f150d',
                borderRadius: 12,
                borderLeft: `5px solid ${COLORS.saffron}`,
                padding: '18px 24px',
                gap: 6,
              },
            },
            h('div', { style: { display: 'flex', fontSize: 28, fontWeight: 700, color: COLORS.gold } }, 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।'),
            h('div', { style: { display: 'flex', fontSize: 21, color: COLORS.textMutedDark } }, 'You have the right to action alone, never to its fruits. — BG 2.47')
          ),
          h(
            'div',
            { style: { display: 'flex', gap: 12 } },
            pill('BG 2.47', { fontSize: 20, px: 20, py: 7 }),
            pill('BG 2.48', { fontSize: 20, px: 20, py: 7 }),
            pill('BG 2.14', { fontSize: 20, px: 20, py: 7 }),
            pill('BG 5.10', { fontSize: 20, px: 20, py: 7 })
          )
        ),
        h(
          'div',
          {
            style: {
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              backgroundColor: COLORS.cardDark,
              borderRadius: 14,
              border: `1.5px solid ${COLORS.borderDark}`,
              padding: '18px 26px',
              marginTop: 'auto',
            },
          },
          h('div', { style: { display: 'flex', fontSize: 24, color: COLORS.textMutedDark } }, 'Ask in English, Hindi or Hinglish...'),
          h(
            'div',
            { style: { display: 'flex', gap: 12 } },
            pill('Mic', { fontSize: 20, px: 22, py: 8, bg: 'rgba(255,248,245,0.08)', border: COLORS.borderDark, color: COLORS.cream }),
            pill('Send', { fontSize: 20, px: 26, py: 8, bg: COLORS.saffron, border: COLORS.saffron, color: '#231a13' })
          )
        )
      )
    )
  );
}
