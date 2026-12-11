# TaskFlow — Görev ve Proje Yönetim Sistemi API

Node.js ve Express.js ile geliştirilmiş RESTful Görev ve Proje Yönetim Sistemi API'si.

- **GitHub Deposu**: https://github.com/ecarmu/software_persona_projects/tree/main/backend/taskflow-api

## Gereksinimler
- **Node.js** `v18+` (önerilen `v22+`)
- **npm** `v9+`

## Kurulum ve Çalıştırma

1. Proje dizinine geçin:
   ```bash
   cd taskflow-api
   ```
2. Bağımlılıkları kurun:
   ```bash
   npm install
   ```
3. Sunucuyu başlatın:
   ```bash
   npm start
   ```
   Geliştirme modunda otomatik yeniden başlatma için:
   ```bash
   npm run dev
   ```
   Sunucu varsayılan olarak `http://localhost:3000` adresinde çalışır.

## Testleri Çalıştırma

Dahili entegrasyon testlerini (CRUD, filtreleme, arama, raporlama, doğrulama ve logger testi) çalıştırmak için:

```bash
npm test
```

Postman ile test etmek için [TaskFlow_API.postman_collection.json](postman/TaskFlow_API.postman_collection.json) dosyasını Postman'e **Import** edebilirsiniz.

## Dokümantasyon
- [Proje Tanıtım Dokümanı](docs/PROJE_TANITIM_DOKUMANI.md)
- [API Dokümantasyonu](docs/API_DOKUMANTASYONU.md)

## Test Ekran Görüntüleri

| Görev Oluşturma (`POST`) | Görev Listeleme (`GET`) | Görev Detayı (`GET /:id`) |
| :---: | :---: | :---: |
| ![POST](screenshots/01_create_task.png) | ![LIST](screenshots/02_list_tasks.png) | ![DETAIL](screenshots/03_task_detail.png) |

| Görev Güncelleme (`PUT`) | Görev Silme (`DELETE`) | Rapor Özeti (`GET /reports/summary`) |
| :---: | :---: | :---: |
| ![PUT](screenshots/04_update_task.png) | ![DELETE](screenshots/05_delete_task.png) | ![SUMMARY](screenshots/06_reports_summary.png) |
