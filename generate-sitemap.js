// generate-sitemap.js
// Run: node generate-sitemap.js
// Place output sitemap.xml in your build/web folder

const fs = require('fs');
const path = require('path');

const BASE_URL = 'https://bhagavad-gita-india.web.app';

const chapters = [
    { chapter: 1, slokas: 47 },
    { chapter: 2, slokas: 72 },
    { chapter: 3, slokas: 43 },
    { chapter: 4, slokas: 42 },
    { chapter: 5, slokas: 29 },
    { chapter: 6, slokas: 47 },
    { chapter: 7, slokas: 30 },
    { chapter: 8, slokas: 28 },
    { chapter: 9, slokas: 34 },
    { chapter: 10, slokas: 42 },
    { chapter: 11, slokas: 55 },
    { chapter: 12, slokas: 20 },
    { chapter: 13, slokas: 35 },
    { chapter: 14, slokas: 27 },
    { chapter: 15, slokas: 20 },
    { chapter: 16, slokas: 24 },
    { chapter: 17, slokas: 28 },
    { chapter: 18, slokas: 78 }
];

function generateSitemap() {
    const urls = [];
    const now = new Date().toISOString().split('T')[0];

    // Homepage
    urls.push({
        loc: BASE_URL + '/',
        lastmod: now,
        changefreq: 'weekly',
        priority: '1.0'
    });

    // App feature & static pages
    [
        { path: '/ask-gita', changefreq: 'weekly', priority: '0.9' },
        { path: '/download', changefreq: 'monthly', priority: '0.7' },
        { path: '/about-us', changefreq: 'monthly', priority: '0.6' },
        { path: '/settings', changefreq: 'monthly', priority: '0.5' },
        { path: '/contact-us', changefreq: 'monthly', priority: '0.4' },
        { path: '/privacy-policy', changefreq: 'yearly', priority: '0.3' },
        { path: '/terms-and-conditions', changefreq: 'yearly', priority: '0.3' },
    ].forEach((page) => {
        urls.push({
            loc: BASE_URL + page.path,
            lastmod: now,
            changefreq: page.changefreq,
            priority: page.priority
        });
    });

    // Chapter pages
    chapters.forEach(({ chapter, slokas }) => {
        urls.push({
            loc: `${BASE_URL}/chapter/${chapter}`,
            lastmod: now,
            changefreq: 'weekly',
            priority: '0.8'
        });

        // Verse pages
        for (let verse = 1; verse <= slokas; verse++) {
            urls.push({
                loc: `${BASE_URL}/chapter/${chapter}/verse/${verse}`,
                lastmod: now,
                changefreq: 'monthly',
                priority: '0.6'
            });
        }
    });

    // Generate XML
    let xml = '<?xml version="1.0" encoding="UTF-8"?>\n';
    xml += '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" ';
    xml += 'xmlns:xhtml="http://www.w3.org/1999/xhtml">\n';

    urls.forEach(url => {
        xml += '  <url>\n';
        xml += `    <loc>${url.loc}</loc>\n`;
        xml += `    <lastmod>${url.lastmod}</lastmod>\n`;
        xml += `    <changefreq>${url.changefreq}</changefreq>\n`;
        xml += `    <priority>${url.priority}</priority>\n`;

        // Add alternate language links for main pages
        if (url.priority >= 0.6) {
            xml += '    <xhtml:link rel="alternate" hreflang="hi" href="' + url.loc + '" />\n';
            xml += '    <xhtml:link rel="alternate" hreflang="en" href="' + url.loc + '" />\n';
            xml += '    <xhtml:link rel="alternate" hreflang="sa" href="' + url.loc + '" />\n';
            xml += '    <xhtml:link rel="alternate" hreflang="x-default" href="' + url.loc + '" />\n';
        }

        xml += '  </url>\n';
    });

    xml += '</urlset>';

    // Write to file
    const outputPath = path.join(__dirname, 'web', 'sitemap.xml');
    fs.mkdirSync(path.dirname(outputPath), { recursive: true });
    fs.writeFileSync(outputPath, xml, 'utf8');

    console.log(`✅ Sitemap generated successfully!`);
    console.log(`📍 Location: ${outputPath}`);
    console.log(`📊 Total URLs: ${urls.length}`);

    return urls.length;
}

// Run the generator
try {
    generateSitemap();
} catch (error) {
    console.error('❌ Error generating sitemap:', error);
    process.exit(1);
}