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
        background: `linear-gradient(135deg, #2b1706 0%, ${COLORS.saffronDeep} 58%, #3c1c00 100%)`,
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
          style: { borderRadius: 16, border: '2px solid rgba(255,220,194,0.55)' },
        }),
        h(
          'div',
          { style: { display: 'flex', flexDirection: 'column' } },
          h('div', { style: { display: 'flex', fontSize: 44, fontWeight: 800, color: '#fff8f5' } }, 'Read, Listen & Share Shlokas'),
          h('div', { style: { display: 'flex', fontSize: 24, color: '#ffe4cc' } }, 'Sanskrit verse, Hindi & English meanings, commentary & built-in audio')
        )
      ),
      pill('Chapter 2  •  Verse 47', {
        bg: 'rgba(26,18,11,0.35)',
        border: 'rgba(255,220,194,0.45)',
        color: '#fff8f5',
        fontSize: 22,
        px: 24,
        py: 10,
      })
    ),
    // Wide shloka reader window
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          flex: 1,
          backgroundColor: COLORS.bgLight,
          borderRadius: 28,
          border: '3px solid rgba(255,220,194,0.65)',
          padding: '48px 58px',
          gap: 32,
          boxShadow: '0 32px 80px rgba(0,0,0,0.42)',
        },
      },
      h(
        'div',
        {
          style: {
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            backgroundColor: COLORS.cardWarm,
            borderRadius: 18,
            border: `2px solid ${COLORS.saffronSoft}`,
            padding: '38px 40px',
            gap: 10,
          },
        },
        h('div', { style: { display: 'flex', fontSize: 46, fontWeight: 800, color: COLORS.saffronDeep } }, 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।'),
        h('div', { style: { display: 'flex', fontSize: 46, fontWeight: 800, color: COLORS.saffronDeep } }, 'मा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि ॥')
      ),
      h(
        'div',
        { style: { display: 'flex', gap: 28, flex: 1 } },
        h(
          'div',
          {
            style: {
              display: 'flex',
              flexDirection: 'column',
              flex: 1,
              backgroundColor: '#ffffff',
              borderRadius: 16,
              border: `2px solid ${COLORS.borderLight}`,
              padding: '30px 34px',
              gap: 12,
            },
          },
          h('div', { style: { display: 'flex', fontSize: 22, fontWeight: 800, color: COLORS.saffronDeep } }, 'HINDI MEANING'),
          h(
            'div',
            { style: { display: 'flex', fontSize: 30, color: COLORS.textDark, lineHeight: 1.5 } },
            'तेरा कर्म करने में ही अधिकार है, उसके फलों में कभी नहीं। तू कर्मों के फल का हेतु मत बन तथा तेरी अकर्मण्यता में भी आसक्ति न हो।'
          )
        ),
        h(
          'div',
          {
            style: {
              display: 'flex',
              flexDirection: 'column',
              flex: 1,
              backgroundColor: '#ffffff',
              borderRadius: 16,
              border: `2px solid ${COLORS.borderLight}`,
              padding: '30px 34px',
              gap: 12,
            },
          },
          h('div', { style: { display: 'flex', fontSize: 22, fontWeight: 800, color: COLORS.saffronDeep } }, 'ENGLISH MEANING'),
          h(
            'div',
            { style: { display: 'flex', fontSize: 29, color: COLORS.textDark, lineHeight: 1.5 } },
            'You have a right to perform your prescribed duties, but you are not entitled to the fruits of your actions. Never be attached to inaction.'
          )
        )
      ),
      h(
        'div',
        { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
        h(
          'div',
          { style: { display: 'flex', gap: 16 } },
          pill('Listen (TTS)', { bg: COLORS.saffronDeep, color: '#fff', border: COLORS.saffronDeep, fontSize: 24, px: 32, py: 12 }),
          pill('Bookmark', { bg: COLORS.cardWarm, color: COLORS.saffronDeep, border: COLORS.borderLight, fontSize: 24, px: 28, py: 12 }),
          pill('Font A+ / A-', { bg: COLORS.cardWarm, color: COLORS.textDark, border: COLORS.borderLight, fontSize: 24, px: 28, py: 12 }),
          pill('Share', { bg: COLORS.cardWarm, color: COLORS.saffronDeep, border: COLORS.borderLight, fontSize: 24, px: 28, py: 12 })
        ),
        h('div', { style: { display: 'flex', fontSize: 22, fontWeight: 600, color: COLORS.textMuted } }, 'shrimadbhagavadgita.web.app')
      )
    )
  );
}
