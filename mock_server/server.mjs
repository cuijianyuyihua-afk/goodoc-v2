// Dependency-free REST fallback permitted by the course (자체 서버).
// Fictional local data only. Do not expose this unauthenticated server to the Internet.
import http from 'node:http';
import { readFileSync, writeFileSync, renameSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import { fileURLToPath } from 'node:url';

const dbFile = process.env.DEMO_DB_PATH || fileURLToPath(new URL('./db.json', import.meta.url));
const port = Number(process.env.PORT || 3000);
const host = process.env.HOST || '127.0.0.1';
const listRoutes = new Set(['records', 'emptyRecords', 'glossary', 'medicines', 'plans']);
const send = (res, status, data) => {
  res.writeHead(status, {'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Methods': 'GET,POST,PATCH,DELETE,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type', 'Cache-Control': 'no-store'});
  res.end(status === 204 ? undefined : JSON.stringify(data));
};
const readDb = () => JSON.parse(readFileSync(dbFile, 'utf8'));
const saveDb = db => { const tmp = dbFile + '.tmp'; writeFileSync(tmp, JSON.stringify(db, null, 2) + '\n'); renameSync(tmp, dbFile); };
const parseBody = async req => {
  let body = '';
  for await (const chunk of req) {
    body += chunk;
    if (Buffer.byteLength(body) > 8192) throw new Error('Body too large');
  }
  const value = JSON.parse(body);
  if (!value || Array.isArray(value) || typeof value !== 'object') throw new Error('Expected object');
  return value;
};
const cleanPlan = plan => {
  const { name, time, note = '', completedOn = '' } = plan;
  if (typeof name !== 'string' || !name.trim() || name.trim().length > 30 ||
      typeof time !== 'string' || !/^(?:[01]\d|2[0-3]):[0-5]\d$/.test(time) ||
      typeof note !== 'string' || note.trim().length > 100 ||
      typeof completedOn !== 'string' || !/^(?:\d{4}-\d{2}-\d{2})?$/.test(completedOn)) return null;
  return { name: name.trim(), time, note: note.trim(), completedOn };
};
const server = http.createServer(async (req, res) => {
  try {
    if (req.method === 'OPTIONS') return send(res, 204, null);
    const parts = new URL(req.url, 'http://localhost').pathname.split('/').filter(Boolean).map(decodeURIComponent);
    const [resource, id] = parts;
    if (!listRoutes.has(resource) || parts.length > 2) return send(res, 404, {error: 'Not found'});
    if (req.method === 'GET') {
      const list = readDb()[resource];
      if (!id) return send(res, 200, list);
      const found = list.find(item => item.id === id);
      return send(res, found ? 200 : 404, found ?? {error:'Not found'});
    }
    if (resource !== 'plans') return send(res, 405, {error:'Read only'});
    if (req.method === 'POST' && !id) {
      const body = await parseBody(req);
      const plan = cleanPlan(body);
      if (!plan) return send(res, 400, {error:'Invalid plan'});
      const db = readDb();
      const item = {id: randomUUID(), ...plan};
      db.plans.push(item); saveDb(db); return send(res, 201, item);
    }
    if (req.method === 'PATCH' && id) {
      const body = await parseBody(req);
      const db = readDb();
      const index = db.plans.findIndex(p=>p.id===id);
      if (index < 0) return send(res, 404, {error:'Not found'});
      const plan = cleanPlan({...db.plans[index], ...body});
      if (!plan) return send(res, 400, {error:'Invalid plan'});
      const item = {id, ...plan}; db.plans[index] = item; saveDb(db);
      return send(res, 200, item);
    }
    if (req.method === 'DELETE' && id) {
      const db = readDb();
      if (!db.plans.some(p=>p.id===id)) return send(res,404,{error:'Not found'});
      db.plans = db.plans.filter(p=>p.id!==id); saveDb(db); return send(res,204,null);
    }
    return send(res,405,{error:'Method not allowed'});
  } catch (err) {
    return send(res, err instanceof SyntaxError || err.message === 'Expected object' || err.message === 'Body too large' ? 400 : 500, {error:'Request failed'});
  }
});
server.listen(port, host, () => console.log('Demo REST server: http://' + host + ':' + server.address().port));
