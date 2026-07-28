# Sefer-Med Proje Raporu

> **Tıbbi Makaleler için AI Destekli Analiz Platformu**
> *Son Güncelleme: 27 Temmuz 2026*

---

## 1. Proje Ne İşe Yarar? (Özet)

**Sefer-Med**, tıbbi araştırma makalelerini (PDF/DOCX/TXT) yükleyip yapay zeka (Groq / Llama 3.1) ile analiz eden, içlerindeki **veri seti varlığını/türünü** ve **ML algoritmalarını** çıkaran bir web uygulamasıdır. Ayrıca **manuel veri seti yükleme** (CSV/JSON/XLSX), **makaleden AI ile sentetik veri üretimi** ve **sohbet asistanı ile veri seti tasarlama** özelliklerini de kapsar.

**5 aşamalı iş akışı:**
1. **Discover (Keşfet)** — Makale yükle, AI ile analiz et ✅
2. **Dataset** — Veri setini görüntüle, manuel yükle veya AI ile üret ✅
3. **Design (Tasarla)** — ML modellerini seç (AI ön-seçimi ile) 🟡
4. **Execute (Çalıştır)** — Model eğitim simülasyonu 🟡
5. **Publish (Yayınla)** — Yayın taslağı oluştur 🟡

> Discover → Dataset aşamaları gerçek AI analizi ve veri işleme yapar. Design/Execute/Publish kısmen prototip aşamasındadır.

---

## 2. Proje Klasör Yapısı

```
sefer-med/
│
├── backend/                         # Rails API Backend (Rails 8.1.3, port 3001)
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   │   ├── analyses_controller.rb        # POST /api/analyze-article
│   │   │   ├── datasets_controller.rb        # Manual Upload, Generate, Show
│   │   │   └── synthetic_sessions_controller.rb  # Chatbot session endpoints
│   │   ├── models/
│   │   │   ├── article.rb, analysis.rb, algorithm.rb
│   │   │   ├── dataset.rb
│   │   │   ├── synthetic_dataset_session.rb
│   │   │   └── synthetic_dataset_message.rb
│   │   └── services/
│   │       ├── text_extractor.rb             # PDF/DOCX/TXT → metin
│   │       ├── groq_client.rb                # Groq API (Llama 3.1)
│   │       ├── analysis_schema.rb            # Dry-schema doğrulama
│   │       ├── dataset_schema.rb             # Dataset şemaları
│   │       ├── dataset_parser.rb             # CSV/JSON/XLSX parse
│   │       └── dataset_parser/
│   │           ├── pdf_extractor.rb
│   │           └── docx_extractor.rb
│   ├── config/
│   │   ├── routes.rb
│   │   ├── database.yml (PostgreSQL)
│   │   └── initializers/cors.rb
│   ├── db/migrate/                    # 6 migration
│   ├── db/schema.rb                   # ~40 tablo
│   ├── Gemfile
│   ├── spec/                          # RSpec testleri (11 test)
│   └── scripts/compare-backends.sh
│
├── lab-sefer-med-frontend/           # Aktif Frontend (Next.js 16, port 3000)
│   ├── app/
│   │   ├── page.jsx                   # ★ Ana uygulama (~2200 satır)
│   │   ├── layout.jsx
│   │   └── globals.css               # ~4400 satır CSS tasarım sistemi
│   ├── lib/
│   │   ├── api.js                     # 8 API fonksiyonu
│   │   ├── mappers.js                 # Backend → Frontend dönüşüm
│   │   ├── mock-data.js              # Merkezi mock veri katmanı
│   │   └── model-mapping.js          # Discover → Design kart eşleme
│   └── next.config.mjs               # Proxy: /api/* → localhost:3001
│
├── nextjs-backend/                    # Eski Next.js backend (referans/arşiv)
│
├── frontend-archive/                  # Eski frontend (referans/arşiv)
│
├── PROJE-RAPORU.md                    # Bu dosya
└── FRONTEND-KARSILASTIRMA-RAPORU.md  # Frontend karşılaştırma raporu
```

---

## 3. Projede Kullanılan Teknolojiler

### Backend (Rails 8.1.3 API-only)
| Teknoloji | Ne İşe Yarar? |
|-----------|---------------|
| **Ruby 3.4.3 / Rails 8.1.3** | Framework |
| **PostgreSQL** | Veritabanı |
| **Puma** | Web sunucu |
| **Groq SDK (Faraday ile)** | Llama 3.1 API'sine bağlanma |
| **pdf-reader** | PDF → metin çıkarma |
| **docx** | DOCX → metin çıkarma |
| **roo** | XLSX okuma |
| **dry-schema** | JSON şema doğrulama (Zod benzeri) |
| **rack-cors** | CORS yönetimi |
| **dotenv-rails** | Ortam değişkenleri |
| **RSpec + WebMock** | Test altyapısı |

### Frontend (lab-sefer-med-frontend)
| Teknoloji | Ne İşe Yarar? |
|-----------|---------------|
| **Next.js 16.2.10** | Framework + API proxy |
| **React 19.2.7** | UI kütüphanesi |
| **Material Symbols** | İkon seti (Google Fonts CDN) |
| **Inter** | Yazı tipi (Google Fonts CDN) |

---

## 4. Backend Mimarisi

### 4.1. API Endpoint'leri

| HTTP | Path | Controller#Action | Açıklama |
|------|------|-------------------|----------|
| POST | `/api/analyze-article` | `analyses#create` | Legacy — makale analizi |
| POST | `/api/v1/analyses` | `analyses#create` | Makale analizi |
| GET | `/api/v1/analyses` | `analyses#index` | Analiz listesi |
| GET | `/api/v1/analyses/:id` | `analyses#show` | Tek analiz |
| POST | `/api/v1/datasets/manual_upload` | `datasets#manual_upload` | CSV/JSON/XLSX yükleme |
| POST | `/api/v1/datasets/generate_from_article` | `datasets#generate_from_article` | Makaleden AI üretimi (2b) |
| GET | `/api/v1/datasets/:id` | `datasets#show` | Dataset detayı |
| POST | `/api/v1/synthetic_sessions` | `synthetic_sessions#create` | Sohbet oturumu başlat |
| GET | `/api/v1/synthetic_sessions/:id` | `synthetic_sessions#show` | Oturum geçmişi |
| POST | `/api/v1/synthetic_sessions/:id/messages` | `synthetic_sessions#messages` | Mesaj gönder |
| POST | `/api/v1/synthetic_sessions/:id/finalize` | `synthetic_sessions#finalize` | Veri seti oluştur |

### 4.2. Veri Modeli

```
Article (1) ──has_one──→ Analysis (1) ──has_many──→ Algorithm (0..N)
                             │
                             └──has_one──→ Dataset (0..1) ← kaynak: article_extracted
                                                         ← kaynak: article_generated
                                                         ← kaynak: manual_upload
                                                         ← kaynak: synthetic_chat

SyntheticDatasetSession (1) ──has_many──→ SyntheticDatasetMessage (0..N)
                             │
                             └──has_one──→ Dataset (0..1) ← kaynak: synthetic_chat
```

### 4.3. Üç Veri Kaynağı Yolu

**2a — Makalede veri seti var (`hasDataset: true`):**
Makale analizi sırasında otomatik `Dataset` kaydı oluşur (`source_type: article_extracted`). Backend makaleden değişken listesi çıkarmayı dener (best-effort). Kullanıcı Dataset sayfasına yönlendirilir, sonra "Design'a Devam Et" ile geçer.

**2b — Makalede veri seti yok (`hasDataset: false`):**
Kullanıcı "Generate Synthetic Dataset from Article" butonuna basar. Backend Groq'a makale özetini gönderir, AI bir veri seti şeması (variables + sample_rows) üretir. Oluşan Dataset `ai_generated: true` rozeti taşır.

**Synthetic Chatbot:**
Kullanıcı ne makale ne hazır veri seti olmadan, sadece fikrini anlatarak bir sohbet asistanı aracılığıyla veri seti tasarlar. Konuşma geçmişi PostgreSQL'de kalıcı olarak saklanır. AI yeterli bilgi topladığında "Veri Setini Oluştur" butonu aktif olur.

**Manual Upload (CSV/JSON/XLSX):**
Kullanıcı hazır bir veri seti dosyasını yükler. Backend dosyayı parse eder (satır/sütun sayısı, hedef değişken tespiti, örnek satırlar çıkarılır).

### 4.4. AI Analiz Süreci

```
Gelen Dosya
  │
  ▼
1. DOSYA KONTROLÜ — MIME türü (pdf/docx/txt/csv/json/xlsx), boyut (max 20MB), boşluk
  │
  ▼
2. METİN ÇIKARMA — PDF → pdf-reader, DOCX → docx, TXT → direkt
  │   Metin > 15.000 karakter → "Methods" bölümüne öncelik ver
  ▼
3. AI ANALİZİ (GroqClient) — llama-3.1-8b-instant, temperature 0.1
  │   JSON response format (json_object)
  │   Sistem promptu: medikal makale analizörü
  ▼
4. ŞEMA DOĞRULAMA — Dry-schema ile (AnalysisSchema)
  │   Hata varsa 1 kez tekrar dener
  ▼
5. KAYIT — Transaction: Article → Analysis → Algorithms (→ Dataset varsa)
  ▼
6. JSON YANIT — Frontend'e döner
```

### 4.5. Hata Kodları

| HTTP | Anlamı |
|------|--------|
| 400 | Dosya gönderilmedi / desteklenmeyen tür / boş dosya |
| 413 | Dosya 20MB'tan büyük |
| 422 | Dosyadan metin çıkarılamadı / parse edilemedi |
| 502 | Groq AI servisi hatası / timeout |
| 404 | Kayıt bulunamadı |
| 500 | Şema doğrulama hatası / beklenmeyen hata |

---

## 5. Frontend Mimarisi

### 5.1. Ana Bileşen: `app/page.jsx` (~2200 satır)

Tüm uygulama tek bir dosyada — ekranlar, state'ler, API çağrıları ve alt bileşenler. Harici state kütüphanesi yok (Redux/Zustand/Context kullanılmaz). 28+ `useState` ile yönetilir.

### 5.2. Ekranlar (5 Aşama + Kilitli Navigasyon)

```
Discover (Keşfet) → Dataset → Design → Execute → Publish
```

- **Discover:** 3 sekme (Article Extract, Manual Upload, Synthetic Dataset)
- **Dataset:** Kaynak özeti, değişken tablosu, satır önizlemesi
- **Design:** 6 model kartı (AI ön-seçimli), optimizasyon ayarları
- **Execute:** Pipeline, metrikler, grafikler (prototip)
- **Publish:** JAMA formatı rapor taslağı (prototip)

Kilitli navigasyon: Design için dataset + en az 1 model gerekli, Execute/Publish için dataset + model gerekli.

### 5.3. API Entegrasyonu

Proxy: `next.config.mjs` → `rewrites()` → `/api/*` → `localhost:3001`

API katmanı: `lib/api.js` (8 fonksiyon)
Mapper: `lib/mappers.js` (backend alanlarını frontend state'ine çevirir)

### 5.4. Tasarım Sistemi

- **CSS:** `globals.css` (~4400 satır), CSS değişkenleri ile tema
- **İkonlar:** Material Symbols (Google Fonts CDN)
- **Yazı Tipi:** Inter
- **Hiçbir hazır UI kütüphanesi kullanılmaz**

### 5.5. Özel Özellikler

- **AI Co-Pilot Tips** — Her ekranda bağlamsal AI önerileri
- **Dataset Status** — Anlık veri seti durumu (satır/sütun/kolon)
- **AI Recommendations** — Discover'da bulunan algoritmalara göre otomatik model ön-seçimi
- **Window Bridge** — `window.seferMedDiscoverUI` / `window.seferMedWorkflowUI` ile harici entegrasyon

---

## 6. Veri Akışı

```
KULLANICI → Discover (makale seçer)
  │
  ▼
lib/api.js analyzeArticle(file) → fetch("/api/analyze-article", POST)
  │
  ▼ [Next.js proxy: /api/* → localhost:3001]
  │
BACKEND Rails → analyses#create:
  1. Dosya validasyonu
  2. TextExtractor → metin çıkar
  3. GroqClient → AI analizi
  4. AnalysisSchema → doğrula
  5. Transaction → Article + Analysis + Algorithms oluştur
  6. hasDataset? varsa → Dataset oluştur (2a)
  7. 2a'da ayrıca → EXTRACT_VARIABLES_PROMPT ile değişken çıkar
  │
  ▼
lib/mappers.js → backend JSON'u frontend formatına çevir
  │
  ▼
Discover ekranı → analiz sonucu göster
  │
  ▼
Kullanıcı "Dataset'e Devam Et" → DatasetView
  │  │
  │  ├─ 2a: GET /api/v1/datasets/:id → variable tablosu, özet
  │  ├─ 2b: AI üretimi → POST /api/v1/datasets/generate_from_article
  │  ├─ Manual: POST /api/v1/datasets/manual_upload → sample_rows
  │  └─ Chatbot: POST /api/v1/synthetic_sessions → sohbet → finalize
  │
  ▼
Kullanıcı "Design'a Devam Et" → DesignView (model ön-seçimi aktif)
```

---

## 7. Projenin Mevcut Durumu

| Özellik | Durum | Açıklama |
|---------|-------|----------|
| 📄 PDF/DOCX/TXT yükleme | ✅ Tamam | Dosya seçme ve yükleme çalışıyor |
| 🤖 AI analizi (Groq) | ✅ Tamam | Llama 3.1 ile gerçek AI analizi |
| 🖥️ Discover arayüzü | ✅ Tamam | 3 sekmeli (Article/Manual/Synthetic) |
| 📊 Dataset sayfası | ✅ Tamam | Özet, variable tablosu, satır önizleme |
| 📁 Manual Upload (CSV/JSON/XLSX) | ✅ Tamam | Backend parse + sample_rows |
| 🤖 2b AI üretimi | ✅ Tamam | Makaleden AI ile sentetik veri |
| 💬 Synthetic Chatbot | ✅ Tamam | Sohbet + finalize (kalıcı mesaj geçmişi) |
| 🎯 Model ön-seçimi (Design) | ✅ Tamam | Discover algoritmalarına göre otomatik |
| 🎨 Design ekranı | 🟡 Prototip | Model seçimi çalışır, backend bağlı değil |
| ⚡ Execute ekranı | 🟡 Prototip | Statik UI, simülasyon verisi |
| 📄 Publish ekranı | 🟡 Prototip | Statik UI, ön izleme |
| 🧠 Gerçek model eğitimi | ❌ Yok | Sadece UI var |
| 🔐 Kullanıcı girişi | ❌ Yok | Oturum/auth yok |
| 🧪 RSpec testleri | ✅ 11 test | Request spec (analiz endpoint'i) |

---

## 8. Projeyi Çalıştırma

### Gereksinimler
- Ruby 3.4.3, PostgreSQL 14+, Node.js 20+
- Groq API anahtarı (https://console.groq.com/keys)

### Adım Adım

```bash
# 1. Backend (Rails, port 3001)
cd backend
cp .env.example .env   # GROQ_API_KEY ekle
bundle install
bin/rails db:create db:migrate
bin/rails s -p 3001

# 2. Frontend (Next.js, port 3000)
cd lab-sefer-med-frontend
npm install
npm run dev

# 3. Tarayıcı → http://localhost:3000
```

### Test

```bash
cd backend && bundle exec rspec    # 11 test
cd lab-sefer-med-frontend && npm run build   # Build kontrolü
```

---

## 9. Desteklenen Dosya Formatları

| Alan | Formatlar | Backend | Limit |
|------|-----------|---------|-------|
| Makale Analizi | PDF, DOCX, TXT | pdf-reader, docx | 20 MB |
| Manual Upload | CSV, JSON, XLSX | CSV(stdlib), JSON, roo | 20 MB |

---

## 10. Önemli Teknik Notlar

1. **Backend Rails API-only, Frontend Next.js 16**
   - Backend: Rails 8.1.3 (PostgreSQL, API-only mode)
   - Frontend: Next.js 16.2.10 (App Router, port 3000)
   - Proxy: `/api/*` → `localhost:3001`

2. **Eski backend (nextjs-backend/) ve eski frontend (frontend-archive/)**
   - Referans/arşiv amaçlıdır, aktif geliştirmede değildir

3. **Harici state management kullanılmaz**
   - Tüm state `useState` ile yönetilir (~30 state)

4. **PostgreSQL veritabanı**
   - Kullanıcı oturumu yoktur ama veri kalıcıdır (analiz/dataset/mesaj kayıtları)

5. **GroqClient iki modda çalışır**
   - `analyze(text)` — tek mesaj, analiz prompt'u
   - `chat(system_prompt, messages)` — çok mesajlı sohbet

6. **Tüm backend servisleri (app/services/)**
   - TextExtractor, GroqClient, AnalysisSchema, DatasetSchema, DatasetParser

---

## 11. Dosyaların Sorumlulukları

### Backend

| Dosya | Sorumluluk |
|-------|-----------|
| `controllers/analyses_controller.rb` | Makale analizi + 2a Dataset oluşturma + değişken çıkarımı |
| `controllers/datasets_controller.rb` | Manual Upload + 2b AI üretimi + Dataset show |
| `controllers/synthetic_sessions_controller.rb` | Chatbot session/messages/finalize |
| `services/groq_client.rb` | Groq API'ye bağlanma, analyze + chat modları |
| `services/text_extractor.rb` | PDF/DOCX/TXT → metin çıkarma |
| `services/analysis_schema.rb` | Makale analizi şema doğrulama |
| `services/dataset_schema.rb` | Dataset şemaları (generate/finalize/chat/variables) |
| `services/dataset_parser.rb` | CSV/JSON/XLSX parse + target column tespiti |

### Frontend

| Dosya | Sorumluluk |
|-------|-----------|
| `app/page.jsx` | Tüm uygulama (ekranlar, state, handler'lar, alt bileşenler) |
| `lib/api.js` | 8 API fonksiyonu (analiz, upload, chat, dataset) |
| `lib/mappers.js` | Backend → frontend veri dönüşümü |
| `lib/mock-data.js` | Merkezi mock veri (Design/Execute/Publish için) |
| `lib/model-mapping.js` | Discover algoritmaları → Design kart eşleme |
| `next.config.mjs` | Proxy `/api/*` → `localhost:3001` |

---

## 12. API Response Şekilleri

### POST /api/analyze-article (başarılı)
```json
{
  "id": 1, "analysisId": 1, "hasDataset": true,
  "datasetType": "clinical records",
  "datasetDescription": "Retrospective cohort of 5,247 patients...",
  "algorithms": [{"name": "Random Forest", "mentioned_as": "Random Forest classifier"}],
  "confidence": "high", "rawSummary": "The study employed...",
  "status": "completed",
  "article": {"filename": "paper.pdf", "fileType": "application/pdf", "fileSize": 12345},
  "createdAt": "...", "updatedAt": "...",
  "datasetId": 1  // hasDataset ise döner (2a)
}
```

### GET /api/v1/datasets/:id
```json
{
  "id": 1, "source_type": "article_extracted",
  "total_rows": null, "total_columns": null,
  "target_column": null, "status": "completed",
  "ai_generated": false,
  "analysis_id": 1,
  "raw_metadata": {
    "dataset_type": "clinical records",
    "dataset_description": "...",
    "variables": [{"name": "age", "type": "numeric", "role": "feature"}, ...],
    "variable_extraction_message": null
  }
}
```

---

## 13. Sık Sorulan Sorular

**S: Proje ne için kullanılır?**
C: Tıbbi makaleleri AI ile analiz ederek veri seti ve ML algoritması çıkarmak için. Ayrıca manuel/sohbet yoluyla veri seti oluşturma imkanı sunar.

**S: Kullanıcı hesabı gerekiyor mu?**
C: Hayır, şu an kullanıcı sistemi yoktur.

**S: Veriler kaydedilir mi?**
C: Evet, PostgreSQL veritabanında analiz, dataset ve sohbet mesajları kalıcı olarak saklanır.

**S: Hangi dosya türleri desteklenir?**
C: Makale için PDF/DOCX/TXT, veri seti için CSV/JSON/XLSX.

**S: AI hangi modeli kullanır?**
C: Groq API üzerinden `llama-3.1-8b-instant`.

---

## 14. Gelecek Geliştirmeler

1. Gerçek model eğitimi — Design/Execute arkasına ML eğitimi
2. Kullanıcı oturumu (auth)
3. Batch analiz — toplu dosya yükleme
4. PDF'den görsel/tablo çıkarma
5. API dokümantasyonu (Swagger)
6. Daha kapsamlı testler (integration, E2E)

---

## 15. Terimler Sözlüğü

| Terim | Açıklama |
|-------|----------|
| **2a** | Makalede hazır veri seti bulunması (auto-extracted) |
| **2b** | Makaleden AI ile sentetik veri üretimi |
| **Synthetic Chatbot** | Sohbet yoluyla veri seti tasarlama |
| **Groq** | Yüksek hızlı AI çip/API (Llama 3.1) |
| **Dry-schema** | Ruby JSON şema doğrulama kütüphanesi |
| **Raw Metadata** | Dataset'in jsonb esnek veri alanı |
| **Sample Rows** | AI üretimi örnek/sentetik satırlar (preview için) |

---

> *Bu rapor, projeyi hiç bilmeyen birinin koda bakmadan tüm mimariyi, veri akışını ve iş mantığını anlayabilmesi için hazırlanmıştır.*
