# TaskFlow API Dokümantasyonu

Temel Adres: `http://localhost:3000` (tüm uçlar hem `/api/...` hem de kısa yol `/...` altında çalışır).

## 1. Görev Oluşturma
**`POST /api/tasks`**

İstek Gövdesi (`application/json`):
```json
{
  "title": "Yeni API uçlarını test et",
  "description": "Postman üzerinden tüm CRUD isteklerini doğrula.",
  "project": "TaskFlow Core",
  "assignee": "arda",
  "priority": "high",
  "status": "pending"
}
```

Başarılı Yanıt (`201 Created`):
```json
{
  "success": true,
  "message": "Görev başarıyla oluşturuldu.",
  "data": {
    "id": "6",
    "title": "Yeni API uçlarını test et",
    "description": "Postman üzerinden tüm CRUD isteklerini doğrula.",
    "project": "TaskFlow Core",
    "assignee": "arda",
    "status": "pending",
    "priority": "high",
    "createdAt": "2026-12-11T10:48:00.000Z",
    "updatedAt": "2026-12-11T10:48:00.000Z"
  }
}
```

Doğrulama Hatası (`400 Bad Request`):
```json
{
  "success": false,
  "message": "Doğrulama hatası (Validation Error).",
  "errors": [
    "title alanı zorunludur ve boş olamaz."
  ]
}
```

## 2. Görev Listeleme, Filtreleme ve Sayfalama
**`GET /api/tasks`**

Desteklenen Query Parametreleri:
- `status`: `pending` | `in_progress` | `completed`
- `priority`: `low` | `medium` | `high`
- `assignee`: çalışan adı (örn. `musa`)
- `sort`: sıralama alanı (`createdAt`, `-createdAt`, `priority`, `-priority`)
- `page` ve `limit`: sayfalama (örn. `?page=1&limit=10`)

## 3. Görev Arama ve Kişi Bazlı Listeleme
- **`GET /api/tasks/search?keyword=backend`**: Başlık, açıklama, proje ve çalışan alanlarında arama yapar.
- **`GET /api/tasks/assignee/musa`**: `musa` isimli çalışana atanmış görevleri döner.

## 4. Görev Detayı, Güncelleme ve Silme
- **`GET /api/tasks/:id`**: Tek görev döner (yoksa `404 Not Found`).
- **`PUT /api/tasks/:id`** veya **`PATCH /api/tasks/:id`**: Görev alanlarını günceller.
- **`DELETE /api/tasks/:id`**: Görevi kalıcı olarak siler.

## 5. Raporlama Servisleri
- **`GET /api/reports/completed`**: Tamamlanan görevleri ve sayısını döner.
- **`GET /api/reports/pending`**: Tamamlanmamış (`pending` + `in_progress`) görevleri döner.
- **`GET /api/reports/summary`**: Durum, öncelik ve çalışan bazlı istatistik özetini döner.
