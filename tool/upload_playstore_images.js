#!/usr/bin/env node
'use strict';

/**
 * Replaces Google Play Store feature graphic and phone screenshots for a listing locale.
 * Uses only Node.js built-ins and verifies PNGs have no alpha channel (colorType === 2).
 *
 * Usage:
 *   node tool/upload_playstore_images.js
 *
 * Required env var (inline JSON or path to JSON file):
 *   PLAY_STORE_SERVICE_ACCOUNT_JSON
 *
 * Optional env vars:
 *   PACKAGE_NAME                     - Defaults to com.gita
 *   LISTING_LANGUAGE                 - Defaults to en-IN
 */

const crypto = require('crypto');
const dns = require('dns');
const fs = require('fs');
const https = require('https');
const path = require('path');

dns.setDefaultResultOrder('ipv4first');

function loadDotEnv(filePath = path.resolve(__dirname, '../.env')) {
  if (!fs.existsSync(filePath)) return;
  for (const raw of fs.readFileSync(filePath, 'utf8').split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq <= 0) continue;
    const key = line.slice(0, eq).trim();
    let val = line.slice(eq + 1).trim();
    if ((val.startsWith('"') && val.endsWith('"')) || (val.startsWith("'") && val.endsWith("'"))) {
      val = val.slice(1, -1);
    }
    if (process.env[key] === undefined) {
      process.env[key] = val;
    }
  }
}

loadDotEnv();

const packageName = process.env.PACKAGE_NAME || 'com.gita';
const language = process.env.LISTING_LANGUAGE || 'en-IN';

const featureGraphicFiles = ['branding/output/01-play-feature-graphic.png'];
const phoneScreenshotFiles = [
  'branding/output/03-play-ss-01-read.png',
  'branding/output/04-play-ss-02-gita-ai.png',
  'branding/output/05-play-ss-03-voice.png',
  'branding/output/06-play-ss-04-privacy.png',
  'branding/output/10-play-phone-landscape.png',
];
const tvBannerFiles = ['branding/output/11-tv-banner.png'];
const landscapeScreenshotFiles = [
  'branding/output/12-desktop-ss-01-read.png',
  'branding/output/13-desktop-ss-02-gita-ai.png',
  'branding/output/14-desktop-ss-03-shloka.png',
  'branding/output/10-play-phone-landscape.png',
];

function b64url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

function assertNoAlphaPng(filePath) {
  const buf = fs.readFileSync(filePath);
  const colorType = buf[25];
  if (colorType !== 2) {
    throw new Error(`${filePath} must be RGB PNG with no alpha (colorType=2), got ${colorType}`);
  }
  return buf;
}

function request(method, urlStr, headers = {}, body = null) {
  return new Promise((resolve, reject) => {
    const u = new URL(urlStr);
    const req = https.request(
      {
        method,
        hostname: u.hostname,
        path: u.pathname + u.search,
        headers,
        family: 4,
      },
      (res) => {
        const chunks = [];
        res.on('data', (c) => chunks.push(c));
        res.on('end', () => resolve({ status: res.statusCode, body: Buffer.concat(chunks).toString('utf8') }));
      }
    );
    req.on('error', reject);
    if (body) req.write(body);
    req.end();
  });
}

async function getAccessToken(sa) {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = b64url(
    JSON.stringify({
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/androidpublisher',
      aud: sa.token_uri,
      exp: now + 3600,
      iat: now,
    })
  );
  const sig = crypto
    .createSign('RSA-SHA256')
    .update(`${header}.${claim}`)
    .sign(sa.private_key, 'base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
  const form = `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${header}.${claim}.${sig}`;
  const res = await request(
    'POST',
    sa.token_uri,
    { 'Content-Type': 'application/x-www-form-urlencoded', 'Content-Length': Buffer.byteLength(form) },
    form
  );
  if (res.status < 200 || res.status >= 300) {
    throw new Error(`OAuth token error (${res.status})`);
  }
  return JSON.parse(res.body).access_token;
}

function resolveServiceAccountJson(value) {
  if (!value) return null;
  const trimmed = value.trim();
  if (trimmed.startsWith('{')) return trimmed;
  if (fs.existsSync(trimmed)) return fs.readFileSync(trimmed, 'utf8');
  throw new Error('PLAY_STORE_SERVICE_ACCOUNT_JSON must be raw JSON or a valid file path.');
}

async function main() {
  const saRaw = resolveServiceAccountJson(
    process.env.PLAY_STORE_SERVICE_ACCOUNT_JSON || process.env.GOOGLE_APPLICATION_CREDENTIALS
  );
  if (!saRaw) {
    throw new Error('Set PLAY_STORE_SERVICE_ACCOUNT_JSON (in env or .env).');
  }
  const sa = JSON.parse(saRaw);

  const preparedFeature = featureGraphicFiles.map((f) => ({ f, buf: assertNoAlphaPng(f) }));
  const preparedPhones = phoneScreenshotFiles.map((f) => ({ f, buf: assertNoAlphaPng(f) }));
  const preparedTvBanner = tvBannerFiles.map((f) => ({ f, buf: assertNoAlphaPng(f) }));
  const preparedLandscape = landscapeScreenshotFiles.map((f) => ({ f, buf: assertNoAlphaPng(f) }));

  const token = await getAccessToken(sa);
  const authJson = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };
  const baseUrl = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}`;
  const uploadBase = `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${packageName}`;

  const editRes = await request('POST', `${baseUrl}/edits`, authJson, '{}');
  if (editRes.status !== 200) throw new Error(`Failed to create edit (${editRes.status})`);
  const editId = JSON.parse(editRes.body).id;

  try {
    async function replaceImages(imageType, items) {
      const del = await request('DELETE', `${baseUrl}/edits/${editId}/listings/${language}/${imageType}`, authJson);
      if (del.status !== 200) throw new Error(`DELETE ${imageType} failed (${del.status}): ${del.body}`);
      for (const { f, buf } of items) {
        const up = await request(
          'POST',
          `${uploadBase}/edits/${editId}/listings/${language}/${imageType}?uploadType=media`,
          { Authorization: `Bearer ${token}`, 'Content-Type': 'image/png', 'Content-Length': buf.length },
          buf
        );
        if (up.status !== 200) throw new Error(`UPLOAD ${imageType} ${f} failed (${up.status}): ${up.body}`);
        console.log(`Uploaded ${imageType}: ${path.basename(f)}`);
      }
    }

    await replaceImages('featureGraphic', preparedFeature);
    await replaceImages('phoneScreenshots', preparedPhones);
    await replaceImages('tvBanner', preparedTvBanner);
    await replaceImages('tvScreenshots', preparedLandscape);
    await replaceImages('sevenInchScreenshots', preparedLandscape);
    await replaceImages('tenInchScreenshots', preparedLandscape);
    await replaceImages('desktopScreenshots', preparedLandscape);

    const v = await request('POST', `${baseUrl}/edits/${editId}:validate`, authJson, '{}');
    if (v.status !== 200) throw new Error(`Validate failed (${v.status}): ${v.body}`);
    const c = await request('POST', `${baseUrl}/edits/${editId}:commit`, authJson, '{}');
    if (c.status !== 200) throw new Error(`Commit failed (${c.status}): ${c.body}`);
    console.log('Play Store graphics committed successfully.');
  } catch (err) {
    await request('DELETE', `${baseUrl}/edits/${editId}`, authJson).catch(() => {});
    throw err;
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
