import { COLORS, FONTS, h, phoneFrame, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1080,
  height: 1920,
  alpha: false,
};

export default function () {
  const screen = h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        flex: 1,
        padding: '18px 28px 28px 28px',
        gap: 20,
        backgroundColor: COLORS.bgDark,
      },
    },
    // AppBar
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          paddingBottom: 14,
          borderBottom: `1.5px solid ${COLORS.borderDark}`,
        },
      },
      h('div', { style: { display: 'flex', fontSize: 30, fontWeight: 800, color: COLORS.cream } }, 'Gita AI'),
      pill('On-Device  •  Offline', {
        bg: 'rgba(79,122,56,0.25)',
        color: '#a9df89',
        border: 'rgba(169,223,137,0.4)',
        fontSize: 17,
        px: 14,
        py: 5,
      })
    ),
    // User bubble
    h(
      'div',
      { style: { display: 'flex', justifyContent: 'flex-end', marginTop: 10 } },
      h(
        'div',
        {
          style: {
            display: 'flex',
            backgroundColor: '#5c3108',
            color: '#fff8f5',
            borderRadius: 12,
            padding: '18px 24px',
            fontSize: 25,
            fontWeight: 600,
            maxWidth: 620,
            lineHeight: 1.35,
          },
        },
        'How do I stay calm when results are out of my control?'
      )
    ),
    // Reasoning trace card
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          backgroundColor: COLORS.cardDark,
          borderRadius: 10,
          border: `1.5px solid ${COLORS.borderDark}`,
          padding: '16px 20px',
          gap: 6,
        },
      },
      h(
        'div',
        { style: { display: 'flex', fontSize: 19, fontWeight: 700, color: COLORS.saffronSoft } },
        'Retrieved 4 relevant shlokas  •  7ms'
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 18, color: COLORS.textMutedDark } },
        'BG 2.47  •  BG 2.48  •  BG 2.14  •  BG 5.10'
      )
    ),
    // AI answer bubble
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          backgroundColor: '#2c1e14',
          borderRadius: 12,
          border: `1.5px solid ${COLORS.borderDark}`,
          padding: '24px 26px',
          gap: 16,
        },
      },
      h(
        'div',
        { style: { display: 'flex', fontSize: 24, color: COLORS.cream, lineHeight: 1.48 } },
        'Lord Krishna teaches Nishkama Karma: focus fully on your duty and effort, without letting anxiety over outcomes control your peace of mind.'
      ),
      h(
        'div',
        {
          style: {
            display: 'flex',
            flexDirection: 'column',
            backgroundColor: '#1f150d',
            borderRadius: 10,
            borderLeft: `4px solid ${COLORS.saffron}`,
            padding: '14px 18px',
            gap: 6,
          },
        },
        h(
          'div',
          { style: { display: 'flex', fontSize: 22, fontWeight: 700, color: COLORS.gold } },
          'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।'
        ),
        h(
          'div',
          { style: { display: 'flex', fontSize: 18, color: COLORS.textMutedDark } },
          'You have the right to action alone, never to its fruits.'
        )
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 10 } },
        pill('BG 2.47', { fontSize: 18, px: 16, py: 6 }),
        pill('BG 2.48', { fontSize: 18, px: 16, py: 6 }),
        pill('BG 2.14', { fontSize: 18, px: 16, py: 6 })
      )
    ),
    // Input bar at bottom
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          backgroundColor: COLORS.cardDark,
          borderRadius: 12,
          border: `1.5px solid ${COLORS.borderDark}`,
          padding: '16px 20px',
          marginTop: 'auto',
        },
      },
      h(
        'div',
        { style: { display: 'flex', fontSize: 22, color: COLORS.textMutedDark } },
        'Ask in English, Hindi or Hinglish...'
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 10 } },
        pill('Mic', { fontSize: 18, px: 16, py: 7, bg: 'rgba(255,248,245,0.08)', border: COLORS.borderDark, color: COLORS.cream }),
        pill('Send', { fontSize: 18, px: 20, py: 7, bg: COLORS.saffron, border: COLORS.saffron, color: '#231a13' })
      )
    )
  );

  return h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        width: '100%',
        height: '100%',
        background: 'linear-gradient(165deg, #120c08 0%, #2b1a0c 55%, #663000 100%)',
        fontFamily: 'Mukta',
        padding: '86px 72px 0 72px',
        position: 'relative',
        overflow: 'hidden',
      },
    },
    h('div', {
      style: {
        display: 'flex',
        position: 'absolute',
        top: 320,
        width: 880,
        height: 880,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.24) 0%, rgba(255,153,51,0) 68%)',
      },
    }),
    pill('LOCAL-FIRST RAG  •  PRIVATE', { fontSize: 22, px: 24, py: 9 }),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 78,
          fontWeight: 800,
          color: '#fff8f5',
          marginTop: 28,
          lineHeight: 1.05,
        },
      },
      'Ask Gita AI'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 66,
          fontWeight: 800,
          color: COLORS.saffron,
          lineHeight: 1.1,
        },
      },
      'Grounded in Shlokas'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 30,
          color: COLORS.cream,
          opacity: 0.9,
          marginTop: 18,
          marginBottom: 56,
        },
      },
      'Runs on your device with optional offline LLMs'
    ),
    phoneFrame(screen, { width: 820, height: 1420, bg: COLORS.bgDark })
  );
}
