import { COLORS, FONTS, ICON_URI, h, pill } from './_shared.mjs';

export { FONTS };

export const FORMAT = {
  width: 1920,
  height: 1080,
  alpha: false,
};

const chapters = [
  { num: '1', title: 'अर्जुन विषाद योग', sub: 'Arjuna Vishada Yoga', count: '47' },
  { num: '2', title: 'सांख्य योग', sub: 'Sankhya Yoga', count: '72' },
  { num: '3', title: 'कर्म योग', sub: 'Karma Yoga', count: '43' },
  { num: '4', title: 'ज्ञान कर्म संन्यास योग', sub: 'Jnana Karma Sanyasa', count: '42' },
  { num: '5', title: 'कर्म संन्यास योग', sub: 'Karma Sanyasa Yoga', count: '29' },
  { num: '6', title: 'आत्म संयम योग', sub: 'Dhyana Yoga', count: '47' },
];

export default function () {
  return h(
    'div',
    {
      style: {
        display: 'flex',
        flexDirection: 'column',
        width: '100%',
        height: '100%',
        background: `linear-gradient(135deg, ${COLORS.bgDark} 0%, ${COLORS.bgDarkMid} 52%, #522600 100%)`,
        fontFamily: 'Mukta',
        padding: '64px 86px',
        gap: 40,
      },
    },
    // Top header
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
          h('div', { style: { display: 'flex', fontSize: 44, fontWeight: 800, color: '#fff8f5' } }, 'All 18 Chapters — Read on the Big Screen'),
          h('div', { style: { display: 'flex', fontSize: 24, color: COLORS.textMutedDark } }, 'Sanskrit, Hindi & English translations designed for Desktop, Tablet & Android TV')
        )
      ),
      pill('18 Chapters  •  700+ Shlokas', { fontSize: 22, px: 24, py: 10 })
    ),
    // Chapter cards wide frame
    h(
      'div',
      {
        style: {
          display: 'flex',
          flex: 1,
          backgroundColor: COLORS.bgLight,
          borderRadius: 28,
          border: '3px solid #6b4c35',
          padding: '40px 44px',
          gap: 32,
          boxShadow: '0 32px 80px rgba(0,0,0,0.48)',
        },
      },
      // Left 2-column grid of chapters
      h(
        'div',
        { style: { display: 'flex', flexDirection: 'column', flex: 1, gap: 22 } },
        ...[0, 2, 4].map((startIdx) =>
          h(
            'div',
            { style: { display: 'flex', gap: 22, flex: 1 } },
            ...chapters.slice(startIdx, startIdx + 2).map((ch) =>
              h(
                'div',
                {
                  style: {
                    display: 'flex',
                    flexDirection: 'column',
                    justifyContent: 'center',
                    flex: 1,
                    backgroundColor: '#ffffff',
                    borderRadius: 16,
                    border: `2px solid ${ch.num === '2' ? COLORS.saffron : COLORS.borderLight}`,
                    padding: '28px 32px',
                    gap: 10,
                  },
                },
                h(
                  'div',
                  { style: { display: 'flex', alignItems: 'center', justifyContent: 'space-between' } },
                  pill(`Chapter ${ch.num}`, {
                    bg: COLORS.cardWarm,
                    color: COLORS.saffronDeep,
                    border: COLORS.borderLight,
                    fontSize: 20,
                    px: 18,
                    py: 6,
                  }),
                  h('div', { style: { display: 'flex', fontSize: 21, fontWeight: 700, color: COLORS.textMuted } }, `${ch.count} Verses`)
                ),
                h('div', { style: { display: 'flex', fontSize: 34, fontWeight: 800, color: COLORS.textDark } }, ch.title),
                h('div', { style: { display: 'flex', fontSize: 24, fontWeight: 600, color: COLORS.saffronDeep } }, ch.sub)
              )
            )
          )
        )
      )
    )
  );
}
