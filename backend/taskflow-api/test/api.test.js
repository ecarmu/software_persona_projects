import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { after, before, describe, it } from 'node:test';
import { createApp } from '../src/app.js';

describe('TaskFlow REST API Integration Tests', () => {
  let server;
  let baseUrl;
  let tmpDir;
  let logFilePath;

  before(async () => {
    tmpDir = await fs.mkdtemp(path.join(os.tmpdir(), 'taskflow-api-test-'));
    const dataFilePath = path.join(tmpDir, 'tasks.json');
    logFilePath = path.join(tmpDir, 'api.log');

    const seed = [
      {
        id: '1',
        title: 'Backend API altyapısı',
        description: 'Express sunucu ve routing kurulumu',
        project: 'TaskFlow',
        assignee: 'musa',
        status: 'completed',
        priority: 'high',
        createdAt: '2026-12-09T10:00:00.000Z',
        updatedAt: '2026-12-09T10:00:00.000Z',
      },
      {
        id: '2',
        title: 'Postman testleri',
        description: 'CRUD testlerini tamamla',
        project: 'QA',
        assignee: 'arda',
        status: 'pending',
        priority: 'medium',
        createdAt: '2026-12-10T10:00:00.000Z',
        updatedAt: '2026-12-10T10:00:00.000Z',
      },
    ];
    await fs.writeFile(dataFilePath, JSON.stringify(seed, null, 2), 'utf-8');

    const app = createApp({
      dataFilePath,
      logFilePath,
      silentConsole: true,
    });

    await new Promise((resolve) => {
      server = app.listen(0, () => {
        const { port } = server.address();
        baseUrl = `http://127.0.0.1:${port}`;
        resolve();
      });
    });
  });

  after(async () => {
    if (server) {
      await new Promise((resolve) => server.close(resolve));
    }
    if (tmpDir) {
      await fs.rm(tmpDir, { recursive: true, force: true });
    }
  });

  it('GET /api/tasks tum gorevleri listeler', async () => {
    const res = await fetch(`${baseUrl}/api/tasks`);
    const body = await res.json();
    assert.equal(res.status, 200);
    assert.equal(body.success, true);
    assert.equal(body.count, 2);
  });

  it('POST /api/tasks yeni gorev olusturur ve validation 400 doner', async () => {
    const badRes = await fetch(`${baseUrl}/api/tasks`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ title: '' }),
    });
    assert.equal(badRes.status, 400);

    const res = await fetch(`${baseUrl}/api/tasks`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        title: 'Logger middleware doğrulaması',
        description: 'Log dosyasının oluştuğunu kontrol et',
        priority: 'high',
        assignee: 'musa',
        project: 'TaskFlow',
      }),
    });
    const body = await res.json();
    assert.equal(res.status, 201);
    assert.equal(body.data.id, '3');
    assert.equal(body.data.status, 'pending');
  });

  it('GET /api/tasks/:id gorev detayini doner, olmayan id icin 404 doner', async () => {
    const res = await fetch(`${baseUrl}/api/tasks/3`);
    const body = await res.json();
    assert.equal(res.status, 200);
    assert.equal(body.data.title, 'Logger middleware doğrulaması');

    const notFound = await fetch(`${baseUrl}/api/tasks/999`);
    assert.equal(notFound.status, 404);
  });

  it('PUT /api/tasks/:id gorevi gunceller', async () => {
    const res = await fetch(`${baseUrl}/api/tasks/3`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status: 'completed', priority: 'medium' }),
    });
    const body = await res.json();
    assert.equal(res.status, 200);
    assert.equal(body.data.status, 'completed');
    assert.equal(body.data.priority, 'medium');
  });

  it('Filtreleme, arama, assignee ve raporlama endpointleri calisir', async () => {
    const filtered = await fetch(`${baseUrl}/tasks?status=completed&page=1&limit=10`);
    const filteredBody = await filtered.json();
    assert.equal(filtered.status, 200);
    assert.equal(filteredBody.count, 2);

    const search = await fetch(`${baseUrl}/tasks/search?keyword=backend`);
    const searchBody = await search.json();
    assert.equal(search.status, 200);
    assert.equal(searchBody.count, 1);

    const byAssignee = await fetch(`${baseUrl}/tasks/assignee/musa`);
    const assigneeBody = await byAssignee.json();
    assert.equal(byAssignee.status, 200);
    assert.equal(assigneeBody.count, 2);

    const summary = await fetch(`${baseUrl}/reports/summary`);
    const summaryBody = await summary.json();
    assert.equal(summary.status, 200);
    assert.equal(summaryBody.data.totalTasks, 3);
    assert.equal(summaryBody.data.byStatus.completed, 2);
  });

  it('DELETE /api/tasks/:id gorevi siler ve logger kayit tutar', async () => {
    const res = await fetch(`${baseUrl}/api/tasks/3`, { method: 'DELETE' });
    assert.equal(res.status, 200);

    const afterDelete = await fetch(`${baseUrl}/api/tasks/3`);
    assert.equal(afterDelete.status, 404);

    // Log dosyasi yaziminin tamamlanmasi icin kisa bekleme
    await new Promise((r) => setTimeout(r, 80));
    const logContent = await fs.readFile(logFilePath, 'utf-8');
    assert.ok(logContent.includes('POST /api/tasks -> 201'));
    assert.ok(logContent.includes('DELETE /api/tasks/3 -> 200'));
  });
});
