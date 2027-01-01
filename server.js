/*
 * 王國大亂鬥 3D — 多人房間同步伺服器（零第三方依賴，Node 18+）
 * 啟動：node server.js  （預設 port 8787，可用 PORT 環境變數覆寫）
 * 網址：http://localhost:8787/?room=ABCD
 * 架構：房主（first joiner / slot 0）跑權威模擬，其餘玩家傳指令，房主 10Hz 廣播快照。
 */
'use strict';
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const PORT = Number(process.env.PORT || 8787);
const DIR = __dirname;
const rooms = new Map();

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon'
};

const server = http.createServer((req, res) => {
  const u = new URL(req.url, 'http://localhost');
  let rel = decodeURIComponent(u.pathname);
  if (rel === '/' || rel === '') rel = '/index.html';
  const file = path.join(DIR, path.normalize(rel).replace(/^([/\\])+/, ''));
  if (!file.startsWith(DIR)) { res.writeHead(403); res.end('Forbidden'); return; }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end('Not found'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file).toLowerCase()] || 'application/octet-stream',
      'Cache-Control': 'no-cache'
    });
    res.end(data);
  });
});

/* ---------- RFC 6455 最小實作 ---------- */
const GUID = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';
function accept(key) {
  return crypto.createHash('sha1').update(key + GUID).digest('base64');
}
function frame(ws, str, opcode = 0x81) {
  const payload = Buffer.from(str);
  const len = payload.length;
  let head;
  if (len < 126) head = Buffer.from([opcode, len]);
  else if (len < 65536) { head = Buffer.alloc(4); head[0] = opcode; head[1] = 126; head.writeUInt16BE(len, 2); }
  else { head = Buffer.alloc(10); head[0] = opcode; head[1] = 127; head.writeBigUInt64BE(BigInt(len), 2); }
  try { ws.write(Buffer.concat([head, payload])); } catch (e) {}
}
function send(ws, obj) { if (ws && !ws.destroyed) frame(ws, JSON.stringify(obj)); }
function attach(ws, onMessage, onClose) {
  let buf = Buffer.alloc(0), closed = false;
  const done = () => { if (closed) return; closed = true; onClose(); };
  ws.on('data', chunk => {
    buf = Buffer.concat([buf, chunk]);
    while (buf.length >= 2) {
      const op = buf[0] & 0x0f, b1 = buf[1];
      const masked = (b1 & 0x80) !== 0;
      let len = b1 & 0x7f, off = 2;
      if (len === 126) { if (buf.length < 4) return; len = buf.readUInt16BE(2); off = 4; }
      else if (len === 127) { if (buf.length < 10) return; len = Number(buf.readBigUInt64BE(2)); off = 10; }
      let mask = null;
      if (masked) { if (buf.length < off + 4) return; mask = buf.subarray(off, off + 4); off += 4; }
      if (buf.length < off + len) return;
      let payload = buf.subarray(off, off + len);
      if (mask) {
        const out = Buffer.alloc(len);
        for (let i = 0; i < len; i++) out[i] = payload[i] ^ mask[i & 3];
        payload = out;
      }
      buf = buf.subarray(off + len);
      if (op === 0x8) { ws.end(); done(); return; }
      if (op === 0x9) { frame(ws, payload.toString(), 0x8a); continue; }
      if (op === 0x1) onMessage(payload.toString('utf8'));
    }
  });
  ws.on('close', done);
  ws.on('error', done);
}

/* ---------- 房間管理 ---------- */
function getRoom(code, n) {
  let r = rooms.get(code);
  if (!r) {
    r = { code, n: (n === 6 ? 6 : 10), clients: new Map(), host: null, lastState: null, phase: 'ready' };
    rooms.set(code, r);
  }
  return r;
}
function slotsOf(r) { return Array.from(r.clients.keys()).sort((a, b) => a - b); }
function broadcast(r, obj, exceptSlot = -1) {
  for (const [slot, ws] of r.clients) if (slot !== exceptSlot) send(ws, obj);
}
function emitPeers(r) {
  const slots = slotsOf(r);
  broadcast(r, { t: 'peers', slots });
  console.log(`[${r.code}] players ${slots.length}/${r.n} slots=${slots.join(',')} host=${r.host}`);
}

server.on('upgrade', (req, socket) => {
  const u = new URL(req.url, 'http://localhost');
  const code = (u.searchParams.get('room') || 'ROOM1').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8) || 'ROOM1';
  const n = Number(u.searchParams.get('n')) === 6 ? 6 : 10;
  const key = req.headers['sec-websocket-key'];
  if (!key) { socket.destroy(); return; }
  socket.write(
    'HTTP/1.1 101 Switching Protocols\r\n' +
    'Upgrade: websocket\r\nConnection: Upgrade\r\n' +
    'Sec-WebSocket-Accept: ' + accept(key) + '\r\n\r\n'
  );
  const r = getRoom(code, n);
  let slot = -1;
  for (let i = 0; i < r.n; i++) if (!r.clients.has(i)) { slot = i; break; }
  if (slot < 0) { send(socket, { t: 'err', msg: '房間已滿' }); socket.end(); return; }
  r.clients.set(slot, socket);
  const isHost = r.host === null || r.host === undefined;
  if (isHost) r.host = slot;

  attach(socket, text => {
    let m;
    try { m = JSON.parse(text); } catch (e) { return; }
    if (m.t === 'join') {
      send(socket, {
        t: 'welcome', slot, host: r.host === slot, slots: slotsOf(r), n: r.n,
        phase: r.phase, state: r.lastState
      });
      emitPeers(r);
    } else if (m.t === 'cmd') {
      if (r.host !== null && r.clients.has(r.host)) send(r.clients.get(r.host), { t: 'cmd', c: m.c, from: slot });
    } else if (m.t === 'state') {
      if (slot !== r.host) return;
      r.lastState = m.s;
      if (m.s && m.s.p) r.phase = m.s.p;
      broadcast(r, { t: 'state', s: m.s, n: m.n, seq: m.seq, asg: m.asg }, slot);
    } else if (m.t === 'ev') {
      broadcast(r, m, slot);
    } else if (m.t === 'hello') {
      broadcast(r, m, slot);
    } else if (m.t === 'lobby') {
      if (slot !== r.host) return;
      broadcast(r, m, slot);
    }
  }, () => {
    r.clients.delete(slot);
    if (r.host === slot) {
      const left = slotsOf(r);
      r.host = left.length ? left[0] : null;
      if (r.host !== null) {
        send(r.clients.get(r.host), {
          t: 'welcome', slot: r.host, host: true, slots: left, n: r.n,
          phase: r.phase, state: r.lastState
        });
        console.log(`[${r.code}] host promoted -> ${r.host}`);
      }
    }
    if (r.clients.size === 0) rooms.delete(r.code);
    else emitPeers(r);
  });
});

server.listen(PORT, () => {
  console.log(`王國大亂鬥 同步伺服器已啟動：http://localhost:${PORT}/`);
  console.log(`開房範例：http://localhost:${PORT}/?room=ABCD`);
});
