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
        padding: '20px 30px 28px 30px',
        gap: 20,
      },
    },
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          paddingBottom: 12,
          borderBottom: `1.5px solid ${COLORS.borderLight}`,
        },
      },
      h('div', { style: { display: 'flex', fontSize: 28, fontWeight: 800, color: COLORS.textDark } }, 'Chapter 2  •  Verse 47'),
      pill('Bookmarked', {
        bg: COLORS.cardWarm,
        color: COLORS.saffronDeep,
        border: COLORS.borderLight,
        fontSize: 17,
        px: 14,
        py: 5,
      })
    ),
    // Sanskrit Shloka Card
    h(
      'div',
      {
        style: {
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          backgroundColor: COLORS.cardWarm,
          borderRadius: 14,
          border: `1.5px solid ${COLORS.saffronSoft}`,
          padding: '32px 26px',
          gap: 10,
        },
      },
      h(
        'div',
        { style: { display: 'flex', fontSize: 32, fontWeight: 800, color: COLORS.saffronDeep, textAlign: 'center' } },
        'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन ।'
      ),
      h(
        'div',
        { style: { display: 'flex', fontSize: 32, fontWeight: 800, color: COLORS.saffronDeep, textAlign: 'center' } },
        'मा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि ॥'
      )
    ),
    // Hindi meaning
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
        },
      },
      h('div', { style: { display: 'flex', fontSize: 19, fontWeight: 800, color: COLORS.saffronDeep } }, 'HINDI MEANING'),
      h(
        'div',
        { style: { display: 'flex', fontSize: 25, color: COLORS.textDark, lineHeight: 1.45 } },
        'तेरा कर्म करने में ही अधिकार है, उसके फलों में कभी नहीं। तू कर्मों के फल का हेतु मत बन तथा तेरी अकर्मण्यता में भी आसक्ति न हो।'
      )
    ),
    // English meaning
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
        },
      },
      h('div', { style: { display: 'flex', fontSize: 19, fontWeight: 800, color: COLORS.saffronDeep } }, 'ENGLISH MEANING'),
      h(
        'div',
        { style: { display: 'flex', fontSize: 24, color: COLORS.textDark, lineHeight: 1.45 } },
        'You have a right to perform your prescribed duties, but you are not entitled to the fruits of your actions. Never be attached to inaction.'
      )
    ),
    // Commentary card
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
        },
      },
      h('div', { style: { display: 'flex', fontSize: 19, fontWeight: 800, color: COLORS.saffronDeep } }, 'COMMENTARY'),
      h(
        'div',
        { style: { display: 'flex', fontSize: 22, color: COLORS.textMuted, lineHeight: 1.45 } },
        'This central verse of Karma Yoga teaches equanimity in action: dedicate your effort wholeheartedly while releasing anxious attachment to outcomes.'
      )
    ),
    // Voice hint bar
    h(
      'div',
      {
        style: {
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          backgroundColor: COLORS.cardWarm,
          borderRadius: 12,
          border: `1.5px solid ${COLORS.borderLight}`,
          padding: '16px 22px',
          fontSize: 21,
          fontWeight: 700,
          color: COLORS.saffronDeep,
        },
      },
      'Now playing in Hindi & English with native TTS'
    ),
    // Action bar
    h(
      'div',
      {
        style: {
          display: 'flex',
          justifyContent: 'space-between',
          gap: 12,
          marginTop: 'auto',
        },
      },
      pill('Listen (TTS)', {
        bg: COLORS.saffronDeep,
        color: '#ffffff',
        border: COLORS.saffronDeep,
        fontSize: 22,
        px: 28,
        py: 14,
      }),
      pill('Font A+ / A-', {
        bg: COLORS.cardWarm,
        color: COLORS.textDark,
        border: COLORS.borderLight,
        fontSize: 22,
        px: 24,
        py: 14,
      }),
      pill('Share', {
        bg: COLORS.cardWarm,
        color: COLORS.saffronDeep,
        border: COLORS.borderLight,
        fontSize: 22,
        px: 28,
        py: 14,
      })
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
        background: `linear-gradient(165deg, #2d1807 0%, ${COLORS.saffronDeep} 58%, #3c1c00 100%)`,
        fontFamily: 'Mukta',
        padding: '86px 72px 0 72px',
        position: 'relative',
        overflow: 'hidden',
      },
    },
    pill('VOICE  •  AUDIO  •  THEMES', { fontSize: 22, px: 24, py: 9, bg: 'rgba(26,18,11,0.35)', border: 'rgba(255,220,194,0.45)', color: '#fff8f5' }),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 76,
          fontWeight: 800,
          color: '#fff8f5',
          marginTop: 28,
          lineHeight: 1.05,
        },
      },
      'Read, Listen &'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 76,
          fontWeight: 800,
          color: '#ffdcb8',
          lineHeight: 1.08,
        },
      },
      'Share Shlokas'
    ),
    h(
      'div',
      {
        style: {
          display: 'flex',
          fontSize: 30,
          color: '#fff8f5',
          opacity: 0.92,
          marginTop: 18,
          marginBottom: 56,
        },
      },
      'Built-in audio playback, custom fonts & bookmarks'
    ),
    phoneFrame(screen, { width: 820, height: 1420 })
  );
}
