/**
 * Brawl Stars API Proxy Server
 *
 * Проксирует запросы к api.brawlstars.com и api.brawlapi.com,
 * добавляя нужные заголовки и обходя CORS/IP-ограничения.
 *
 * Запуск:  node server.js
 * Порт:    3000 (или PORT из env)
 */

require('dotenv').config();

const http  = require('http');
const https = require('https');
const url   = require('url');

const PORT        = process.env.PORT || 3000;
const BS_TOKEN    = process.env.BS_TOKEN || '';   // токен Brawl Stars API
const BS_BASE     = 'https://api.brawlstars.com/v1';
const BRAWLAPI    = 'https://api.brawlapi.com/v1';

// ---------- CORS headers ----------
function setCors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Authorization, Content-Type');
}

// ---------- upstream request ----------
function proxyRequest(targetUrl, extraHeaders, res) {
  const parsed = url.parse(targetUrl);
  const options = {
    hostname: parsed.hostname,
    path:     parsed.path,
    method:   'GET',
    timeout:  15000,
    headers: {
      'Accept':     'application/json',
      'User-Agent': 'BrawlProxy/1.0',
      ...extraHeaders,
    },
  };

  console.log(`  → upstream: ${parsed.hostname}${parsed.path}`);

  const req = https.request(options, (upstream) => {
    console.log(`  ← upstream status: ${upstream.statusCode}`);
    res.writeHead(upstream.statusCode, {
      'Content-Type': 'application/json',
      ...getCorsHeaders(),
    });
    upstream.pipe(res);
  });

  req.on('timeout', () => {
    console.error('[proxy timeout]', targetUrl);
    req.destroy();
    res.writeHead(504, getCorsHeaders());
    res.end(JSON.stringify({ error: 'upstream timeout' }));
  });

  req.on('error', (err) => {
    console.error('[proxy error]', err.message);
    if (!res.headersSent) {
      res.writeHead(502, getCorsHeaders());
      res.end(JSON.stringify({ error: 'upstream error', detail: err.message }));
    }
  });

  req.end();
}

function getCorsHeaders() {
  return {
    'Access-Control-Allow-Origin':  '*',
    'Access-Control-Allow-Methods': 'GET, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
  };
}

// ---------- route map ----------
// GET /api/*      -> https://api.brawlstars.com/v1/*  (прозрачный прокси)
// GET /brawlapi/* -> https://api.brawlapi.com/v1/*

const server = http.createServer((req, res) => {
  // Preflight
  if (req.method === 'OPTIONS') {
    setCors(res);
    res.writeHead(204);
    res.end();
    return;
  }

  if (req.method !== 'GET') {
    res.writeHead(405, getCorsHeaders());
    res.end(JSON.stringify({ error: 'Method Not Allowed' }));
    return;
  }

  const parsedUrl = url.parse(req.url, true);
  const path = parsedUrl.pathname;

  console.log(`[${new Date().toISOString()}] ${req.method} ${path}`);

  // ── /brawlapi/* ── проксируем в api.brawlapi.com ──────────────────────────
  if (path.startsWith('/brawlapi/')) {
    const upstreamPath = path.replace('/brawlapi', '');
    const targetUrl = `${BRAWLAPI}${upstreamPath}`;
    proxyRequest(targetUrl, {}, res);
    return;
  }

  // ── /api/* ── проксируем в api.brawlstars.com ─────────────────────────────
  if (!path.startsWith('/api/')) {
    res.writeHead(404, getCorsHeaders());
    res.end(JSON.stringify({ error: 'Not found' }));
    return;
  }

  const bsHeaders = {};
  if (BS_TOKEN) {
    bsHeaders['Authorization'] = `Bearer ${BS_TOKEN}`;
  }

  // Просто отрезаем /api и передаём остаток напрямую в BS API
  const bsPath = path.replace(/^\/api/, '');
  if (!bsPath) {
    res.writeHead(404, getCorsHeaders());
    res.end(JSON.stringify({ error: 'Not found' }));
    return;
  }

  proxyRequest(`${BS_BASE}${bsPath}`, bsHeaders, res);
});

server.listen(PORT, () => {
  console.log(`Brawl Stars proxy running on http://localhost:${PORT}`);
  if (!BS_TOKEN) {
    console.warn('  [warn] BS_TOKEN не задан — клиент должен передавать Authorization сам');
  }
});
