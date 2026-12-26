#!/usr/bin/env node
'use strict';

/**
 * Uploads an Android App Bundle (.aab) to Google Play using the Android Publisher v3 API.
 * Uses only Node.js built-ins (no external dependencies).
 *
 * Environment variables:
 *   PLAY_STORE_SERVICE_ACCOUNT_JSON  - Full JSON contents of the GCP service account key
 *   PACKAGE_NAME                     - Android applicationId (e.g. com.gita)
 *   AAB_PATH                         - Path to app-release.aab
 *   TRACK                            - Target track: internal | alpha | beta | production
 *   STATUS                           - Release status (default: completed)
 *   WHATSNEW_DIR                     - Optional directory of whatsnew-<locale> files
 *   RETAIN_VERSION_CODES             - Optional comma-separated versionCodes to keep active
 *                                      (defaults to "9" on internal track because vc=9 is a
 *                                      legacy Wear OS-only bundle required for upgrade path)
 *   RELEASE_NAME                     - Optional release name override
 *   DRY_RUN                          - If "true", validates the edit and deletes it instead of committing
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

function resolveServiceAccountJson(value) {
  if (!value) return null;
  const trimmed = value.trim();
  if (trimmed.startsWith('{')) return trimmed;
  if (fs.existsSync(trimmed)) return fs.readFileSync(trimmed, 'utf8');
  throw new Error('PLAY_STORE_SERVICE_ACCOUNT_JSON must be raw JSON or a valid file path.');
}

const saRaw = resolveServiceAccountJson(
  process.env.PLAY_STORE_SERVICE_ACCOUNT_JSON || process.env.GOOGLE_APPLICATION_CREDENTIALS
);
const packageName = process.env.PACKAGE_NAME || 'com.gita';
const aabPath = process.env.AAB_PATH || 'build/app/outputs/bundle/release/app-release.aab';
const track = process.env.TRACK || 'internal';
const status = process.env.STATUS || 'completed';
const whatsNewDir = process.env.WHATSNEW_DIR || 'distribution/whatsnew';
const retainEnv =
  process.env.RETAIN_VERSION_CODES !== undefined
    ? process.env.RETAIN_VERSION_CODES
    : track === 'internal'
      ? '9'
      : '';
const dryRun = process.env.DRY_RUN === 'true';

function b64url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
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
        res.on('end', () => {
          const text = Buffer.concat(chunks).toString('utf8');
          resolve({ status: res.statusCode, text });
        });
      }
    );
    req.on('error', reject);
    if (body) {
      if (typeof body.pipe === 'function') {
        body.pipe(req);
        return;
      }
      req.write(body);
    }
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
  const signature = crypto
    .createSign('RSA-SHA256')
    .update(`${header}.${claim}`)
    .sign(sa.private_key, 'base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');

  const form = `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${header}.${claim}.${signature}`;
  const res = await request(
    'POST',
    sa.token_uri,
    {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Content-Length': Buffer.byteLength(form),
    },
    form
  );
  if (res.status < 200 || res.status >= 300) {
    throw new Error(`OAuth token error (${res.status}): ${res.text}`);
  }
  const parsed = JSON.parse(res.text);
  if (!parsed.access_token) {
    throw new Error(`Missing access_token in response: ${res.text}`);
  }
  return parsed.access_token;
}

function loadReleaseNotes(dir, enabledLanguages) {
  if (!dir || !fs.existsSync(dir)) return [];
  const notes = [];
  for (const entry of fs.readdirSync(dir)) {
    if (!entry.startsWith('whatsnew-')) continue;
    const lang = entry.slice('whatsnew-'.length).trim();
    if (enabledLanguages.size > 0 && !enabledLanguages.has(lang)) {
      continue;
    }
    const text = fs.readFileSync(path.join(dir, entry), 'utf8').trim();
    if (!text) continue;
    if (text.length > 500) {
      throw new Error(`Release notes for '${lang}' exceed 500 chars (${text.length}).`);
    }
    notes.push({ language: lang, text });
  }
  return notes;
}

async function main() {
  if (!saRaw) {
    throw new Error('Set PLAY_STORE_SERVICE_ACCOUNT_JSON or GOOGLE_APPLICATION_CREDENTIALS (in env or .env).');
  }
  if (!fs.existsSync(aabPath)) {
    throw new Error(`AAB file not found at ${aabPath}`);
  }

  const sa = JSON.parse(saRaw);
  const token = await getAccessToken(sa);
  const jsonHeaders = {
    Authorization: `Bearer ${token}`,
    'Content-Type': 'application/json',
  };
  const baseUrl = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}`;

  // 1. Create edit
  const editRes = await request('POST', `${baseUrl}/edits`, jsonHeaders, '{}');
  if (editRes.status < 200 || editRes.status >= 300) {
    throw new Error(`Failed to create edit (${editRes.status}): ${editRes.text}`);
  }
  const editId = JSON.parse(editRes.text).id;

  try {
    // 2. Upload AAB
    const stat = fs.statSync(aabPath);
    const uploadUrl = `https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/${packageName}/edits/${editId}/bundles?uploadType=media`;
    const uploadRes = await request(
      'POST',
      uploadUrl,
      {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/octet-stream',
        'Content-Length': stat.size,
      },
      fs.createReadStream(aabPath)
    );
    if (uploadRes.status < 200 || uploadRes.status >= 300) {
      throw new Error(`Failed to upload bundle (${uploadRes.status}): ${uploadRes.text}`);
    }
    const bundle = JSON.parse(uploadRes.text);
    const newVersionCode = String(bundle.versionCode);

    // 3. Read enabled listing languages (to avoid invalid locale errors)
    const enabledLanguages = new Set();
    const listingsRes = await request('GET', `${baseUrl}/edits/${editId}/listings`, jsonHeaders);
    if (listingsRes.status === 200) {
      const listings = JSON.parse(listingsRes.text).listings || [];
      for (const l of listings) {
        if (l.language) enabledLanguages.add(l.language);
      }
    }
    const releaseNotes = loadReleaseNotes(whatsNewDir, enabledLanguages);

    // 4. Read current track so retained legacy versionCodes are preserved only if present
    const versionCodesSet = new Set([newVersionCode]);
    const requestedRetain = retainEnv
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    if (requestedRetain.length > 0) {
      const trackRes = await request(
        'GET',
        `${baseUrl}/edits/${editId}/tracks/${encodeURIComponent(track)}`,
        jsonHeaders
      );
      if (trackRes.status === 200) {
        const trackData = JSON.parse(trackRes.text);
        const existingCodes = new Set();
        for (const rel of trackData.releases || []) {
          for (const vc of rel.versionCodes || []) existingCodes.add(String(vc));
        }
        for (const vc of requestedRetain) {
          if (existingCodes.has(vc)) {
            versionCodesSet.add(vc);
          }
        }
      }
    }

    const versionCodes = [...versionCodesSet].sort((a, b) => Number(a) - Number(b));
    const release = {
      name: process.env.RELEASE_NAME
        ? `${newVersionCode} (${process.env.RELEASE_NAME})`
        : `${newVersionCode}`,
      versionCodes,
      status,
    };
    if (releaseNotes.length > 0) {
      release.releaseNotes = releaseNotes;
    }

    // 5. Update track
    const putRes = await request(
      'PUT',
      `${baseUrl}/edits/${editId}/tracks/${encodeURIComponent(track)}`,
      jsonHeaders,
      JSON.stringify({ track, releases: [release] })
    );
    if (putRes.status < 200 || putRes.status >= 300) {
      throw new Error(`Failed to update track (${putRes.status}): ${putRes.text}`);
    }

    // 6. Validate edit before committing
    const validateRes = await request('POST', `${baseUrl}/edits/${editId}:validate`, jsonHeaders, '{}');
    if (validateRes.status < 200 || validateRes.status >= 300) {
      throw new Error(`Edit validation failed (${validateRes.status}): ${validateRes.text}`);
    }

    if (dryRun) {
      await request('DELETE', `${baseUrl}/edits/${editId}`, jsonHeaders);
      return;
    }

    // 7. Commit edit
    const commitRes = await request('POST', `${baseUrl}/edits/${editId}:commit`, jsonHeaders, '{}');
    if (commitRes.status < 200 || commitRes.status >= 300) {
      throw new Error(`Failed to commit edit (${commitRes.status}): ${commitRes.text}`);
    }
  } catch (err) {
    // Best-effort cleanup of abandoned edit
    await request('DELETE', `${baseUrl}/edits/${editId}`, jsonHeaders).catch(() => {});
    throw err;
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
