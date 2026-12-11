# TaskFlow — Akıllı Görev Yönetimi (React + TypeScript + Tailwind CSS)

Web Geliştirme; JavaScript Proje Yönergesi kapsamında geliştirilmiş, **React 19**, **TypeScript**, **Vite**, **Tailwind CSS** ve **LocalStorage** tabanlı modern TODO / Görev Yönetimi uygulamasıdır.

- **Canlı Demo (Netlify)**: https://taskflow-todo-arda.netlify.app
- **GitHub Deposu**: https://github.com/ecarmu/software_persona_projects/tree/main/web_gelistirme/taskflow-todo

## Özellikler (Tam CRUD + Kalıcı Veri)

- **Ekleme (`Create`)**: Başlık doğrulaması, açıklama, kategori (`İş`, `Eğitim`, `Kişisel`, `Alışveriş`), öncelik (`Düşük`, `Orta`, `Yüksek`) ve hedef tarih ile yeni görev oluşturma.
- **Listeleme ve Filtreleme (`Read`)**: Durum sekmesi (`Tümü`, `Bekleyen`, `Tamamlanan`), kategori filtresi, anlık arama kutusu ve özet istatistik kartları.
- **Güncelleme (`Update`)**: Tek tıkla tamamlandı/bekleyen durumuna geçirme ve düzenleme penceresi (`EditTaskModal`) üzerinden tüm görev alanlarını güncelleme.
- **Silme (`Delete`)**: Tekil görev silme ve tamamlanan tüm görevleri toplu temizleme.
- **LocalStorage Desteği**: Veriler `taskflow_tasks_v1` anahtarıyla tarayıcıda saklanır; sayfa yenilendiğinde kaybolmaz.

## Klasör Yapısı

```text
taskflow-todo/
├── public/
├── screenshots/
│   ├── desktop.png          # Masaüstü görünümü ekran görüntüsü
│   ├── edit-modal.png       # Güncelleme penceresi ekran görüntüsü
│   └── mobile.png           # Mobil görünüm ekran görüntüsü
├── src/
│   ├── Components/          # Yeniden kullanılabilir UI bileşenleri
│   │   ├── EditTaskModal.tsx
│   │   ├── Navbar.tsx
│   │   ├── StatsCards.tsx
│   │   ├── TaskFilterBar.tsx
│   │   ├── TaskForm.tsx
│   │   ├── TaskItem.tsx
│   │   └── TaskList.tsx
│   ├── Interfaces/          # TypeScript arayüzleri ve tipleri
│   │   └── ITask.ts
│   ├── Pages/               # Sayfa bileşenleri
│   │   └── HomePage.tsx
│   ├── App.tsx
│   ├── index.css
│   └── main.tsx
├── index.html
├── netlify.toml             # Netlify derleme ve SPA yönlendirme ayarları
├── package.json
└── vite.config.ts
```

## Kurulum ve Çalıştırma

```bash
cd taskflow-todo
npm install
npm run dev
```

Üretim derlemesi almak için:

```bash
npm run build
```

## Netlify ile Yayına Alma

Projede `netlify.toml` hazır olarak bulunur (`build command: npm run build`, `publish: dist`):
1. Projeyi GitHub üzerinde **public** bir repository olarak paylaşın.
2. Netlify hesabınızdan **Add new site -> Import an existing project** adımıyla GitHub reponuzu bağlayın veya `npm run build` sonrası oluşan `dist/` klasörünü Netlify'a sürükleyip bırakın.

## Ekran Görüntüleri

| Masaüstü Görünümü | Güncelleme (Edit Modal) | Mobil Görünüm |
| :---: | :---: | :---: |
| ![Masaüstü](screenshots/desktop.png) | ![Güncelleme](screenshots/edit-modal.png) | ![Mobil](screenshots/mobile.png) |
