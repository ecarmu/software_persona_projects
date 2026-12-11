# TaskFlow — Proje Tanıtım Dokümanı

## 1. Projenin Amacı
**TaskFlow**, Node.js ve Express.js kullanılarak geliştirilmiş, ekip içi görev, proje ve sorumluluk takibini sağlayan RESTful API sistemidir. Bu proje, Backend Geliştirme eğitimi kapsamında kazanılan HTTP protokolü, REST mimarisi, routing, middleware geliştirme, CRUD operasyonları ve JSON tabanlı veri yönetimi becerilerini tek bir çalışır uygulamada birleştirmeyi hedefler.

## 2. Proje Senaryosu
Bir yazılım geliştirme ekibi; devam eden projelerdeki görevleri merkezi bir API üzerinden yönetmek istemektedir. Sistem şu iş ihtiyaçlarını karşılar:
- Yeni görevlerin oluşturulması ve ilgili ekip üyesine (`assignee`) atanması
- Görev durumlarının (`pending`, `in_progress`, `completed`) ve önceliklerinin (`low`, `medium`, `high`) takip edilmesi
- Mevcut görevlerin listelenmesi, detayının incelenmesi, güncellenmesi ve silinmesi
- İsteğe bağlı olarak görevlerin duruma/önceliğe göre filtrelenmesi, anahtar kelime ile aranması, sayfalanması ve özet raporların üretilmesi
- Gelen her API isteğinin zaman damgası ve durum koduyla kayıt altına alınması (`Logger Middleware`)

## 3. Veri Modeli Tasarımı (`Task`)
Görev kayıtları `src/data/tasks.json` dosyasında aşağıdaki JSON şemasıyla saklanır:

| Alan | Tip | Açıklama |
| --- | --- | --- |
| `id` | `string` | Otomatik artan benzersiz görev kimliği |
| `title` | `string` | Görev başlığı (zorunlu) |
| `description` | `string` | Görev açıklaması (zorunlu) |
| `project` | `string` | Bağlı olduğu proje adı (varsayılan: `"Genel"`) |
| `assignee` | `string` | Görevin atandığı çalışan (zorunlu) |
| `status` | `string` | `pending`, `in_progress` veya `completed` |
| `priority` | `string` | `low`, `medium` veya `high` |
| `createdAt` | `string` | Oluşturulma zamanı (ISO 8601) |
| `updatedAt` | `string` | Son güncelleme zamanı (ISO 8601) |

## 4. Sistem Mimarisi ve Klasörleme
Proje sorumlulukların ayrılması (Separation of Concerns) ilkesiyle katmanlı olarak yapılandırılmıştır:
- **`src/app.js` & `src/server.js`**: Express uygulamasının başlatılması, JSON gövde ayrıştırma, middleware ve router bağlantıları.
- **`src/routes/`**: HTTP metotları ve endpoint yollarının tanımlandığı yönlendirme katmanı (`taskRoutes.js`, `reportRoutes.js`).
- **`src/controllers/`**: İstek parametrelerini işleyip uygun HTTP durum kodlarıyla yanıt üreten kontrolcüler (`taskController.js`, `reportController.js`).
- **`src/services/taskStore.js`**: `fs/promises` ile JSON dosyasına kalıcı okuma/yazma yapan veri erişim katmanı.
- **`src/middleware/`**:
  - `logger.js`: Tüm istekleri konsola ve `logs/api.log` dosyasına kaydeder.
  - `validateTask.js`: Gönderilen JSON verilerini doğrular, eksik/hatalı alanlarda `400 Bad Request` döner.
  - `errorHandler.js`: Tanımsız rotalarda `404`, bozuk JSON ve beklenmeyen hatalarda standart JSON hata yanıtı üretir.

## 5. Endpoint Özeti
| Metot | Endpoint | Açıklama |
| --- | --- | --- |
| `GET` | `/api/tasks` | Tüm görevleri listeler (filtre, sıralama, sayfalama destekli) |
| `POST` | `/api/tasks` | Yeni görev oluşturur (`201 Created`) |
| `GET` | `/api/tasks/:id` | ID'ye göre tek görev detayı getirir |
| `PUT` / `PATCH` | `/api/tasks/:id` | Görev bilgilerini günceller |
| `DELETE` | `/api/tasks/:id` | Görevi sistemden siler |
| `GET` | `/api/tasks/search?keyword=...` | Anahtar kelimeye göre görev arar |
| `GET` | `/api/tasks/assignee/:name` | Belirli çalışana atanmış görevleri listeler |
| `GET` | `/api/reports/completed` | Tamamlanan görev raporu |
| `GET` | `/api/reports/pending` | Bekleyen görev raporu |
| `GET` | `/api/reports/summary` | Durum, öncelik ve kişi bazlı sistem özeti |

> Not: Kolay test edilebilirlik için `/api/tasks` ve `/api/reports` rotaları aynı zamanda kısa yol olarak `/tasks` ve `/reports` adreslerinde de aktiftir.
