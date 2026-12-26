import { COLORS, FONTS, ICON_URI, h, phoneFrame, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1080,
  height: 1920,
  alpha: false,
};

const chapters = [
  { num: '1', title: 'अर्जुन विषाद योग', sub: 'Arjuna Vishada Yoga', count: '47 Verses' },
  { num: '2', title: 'सांख्य योग', sub: 'Sankhya Yoga', count: '72 Verses' },
  { num: '3', title: 'कर्म योग', sub: 'Karma Yoga', count: '43 Verses' },
  { num: '4', title: 'ज्ञान कर्म संन्यास योग', sub: 'Jnana Karma Sanyasa Yoga', count: '42 Verses' },
  { num: '5', title: 'कर्म संन्यास योग', sub: 'Karma Sanyasa Yoga', count: '29 Verses' },
  { num: '6', title: 'आत्म संयम योग', sub: 'Dhyana Yoga', count: '47 Verses' },
];

export default function () {
  const screen = h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        flex: 1,
        padding: '18px 28px 28px 28px',
        gap: 18,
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
          paddingBottom: 10,
          borderBottom: `1.5px solid ${COLORS.borderLight}`,
        },
      },
      h(
        'div',
        { style: { display: 'flex', alignItems: 'center', gap: 14 } },
        h('img', { src: ICON_URI, width: 44, height: 44, style: { borderRadius: 10 } }),
        h(
          'div',
          { style: { display: 'flex', fontSize: 30, fontWeight: 800, color: COLORS.textDark } },
          'Bhagavad Gita'
        )
      ),
      pill('EN / हिं', {
        bg: COLORS.cardWarm,
        color: COLORS.saffronDeep,
        border: COLORS.borderLight,
        fontSize: 18,
        px: 16,
        py: 6,
      })
    ),
    // Chapter list cards
    ...chapters.map((ch) =>
      h(
        'div',
        {
          style: {
            display: 'flex',
            flexDirection: 'column',
            backgroundColor: COLORS.cardLight,
            borderRadius: 12,
            border: `1.5px solid ${COLORS.borderLight}`,
            padding: '22px 24px',
            gap: 8,
            boxShadow: '0 4px 14px rgba(143, 78, 0, 0.06)',
          },
        },
        h(
          'div',
          { style: { display: 'flex', alignItems: 'center', justifyContent: 'space-between' } },
          h(
            'div',
            { style: { display: 'flex', alignItems: 'center', gap: 14 } },
            h(
              'div',
              {
                style: {
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  backgroundColor: COLORS.cardWarm,
                  color: COLORS.saffronDeep,
                  borderRadius: 8,
                  padding: '4px 14px',
                  fontSize: 20,
                  fontWeight: 800,
                },
              },
              `Ch ${ch.num}`
            ),
            h(
              'div',
              { style: { display: 'flex', fontSize: 27, fontWeight: 800, color: COLORS.textDark } },
              ch.title
            )
          ),
          h(
            'div',
            { style: { display: 'flex', fontSize: 19, fontWeight: 600, color: COLORS.textMuted } },
            ch.count
          )
        ),
        h(
          'div',
          { style: { display: 'flex', fontSize: 22, fontWeight: 600, color: COLORS.saffronDeep } },
          ch.sub
        )
      )
    ),
    // Bottom FAB mock
    h(
      'div',
      { style: { display: 'flex', justifyContent: 'flex-end', marginTop: 'auto', paddingTop: 10 } },
      h(
        'div',
        {
          style: {
            display: 'flex',
            alignItems: 'center',
            gap: 12,
            backgroundColor: COLORS.saffronDeep,
            color: '#ffffff',
            borderRadius: 12,
            padding: '16px 28px',
            fontSize: 24,
            fontWeight: 700,
            boxShadow: '0 10px 24px rgba(143, 78, 0, 0.35)',
          },
        },
        'Ask Gita AI'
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
        background: `linear-gradient(165deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #5c2b00 100%)`,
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
        top: 260,
        width: 900,
        height: 900,
        borderRadius: 999,
        background: 'radial-gradient(circle, rgba(255,153,51,0.22) 0%, rgba(255,153,51,0) 70%)',
      },
    }),
    pill('18 CHAPTERS  •  700+ SHLOKAS', { fontSize: 22, px: 24, py: 9 }),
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
          textAlign: 'center',
        },
      },
      'Read the Complete'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 78,
          fontWeight: 800,
          color: COLORS.saffron,
          lineHeight: 1.08,
          textAlign: 'center',
        },
      },
      'Bhagavad Gita'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 31,
          fontWeight: 400,
          color: COLORS.cream,
          opacity: 0.9,
          marginTop: 18,
          marginBottom: 56,
          textAlign: 'center',
        },
      },
      'Sanskrit shlokas with Hindi & English translations'
    ),
    phoneFrame(screen, { width: 820, height: 1420 })
  );
}
