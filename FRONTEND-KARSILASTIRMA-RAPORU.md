# Frontend Karşılaştırma Raporu — `frontend/` vs `lab-sefer-med-frontend/`

> Amaç: İki frontend'in kod yapısını, API entegrasyon seviyesini ve Rails API-only backend'e geçişe hazırlık durumunu karşılaştırmak.

---

## 1. Genel Karşılaştırma

| Özellik | `frontend/` | `lab-sefer-med-frontend/` |
|---|---|---|
| **Next.js Sürümü** | 15.4.0 (sabit) | `"latest"` (belirsiz) |
| **React Sürümü** | 19.1.0 (sabit) | `"latest"` (belirsiz) |
| **Kod Dili** | JavaScript (JSX) | JavaScript (JSX) |
| **Ana Bileşen** | `components/SeferMedApp.jsx` (~1317 satır) | `app/page.jsx` (~1967 satır) |
| **CSS Miktarı** | ~1.521 satır (`globals.css`) | ~4.419 satır (`globals.css`) |
| **İkon Sistemi** | ~25 adet inline SVG fonksiyonu | Google Material Symbols (CDN) |
| **Yazı Tipi** | Sistem fontu | Inter (Google Fonts CDN) |
| **Bileşen Düzeni** | `components/` klasörü var (tek dosya) | `components/` klasörü yok (hepsi page.jsx'te) |

---

## 2. API Entegrasyon Karşılaştırması

### `frontend/` — ✅ Gerçek API Entegrasyonu Var

| Katman | Dosya | Ne Yapıyor? |
|--------|-------|-------------|
| API Çağrısı | `lib/api.js` | `fetch("/api/analyze-article", POST)` ile dosya gönderir |
| Proxy | `next.config.mjs` | `/api/*` → `localhost:3001` |
| Veri Dönüşümü | `lib/mappers.js` | Backend JSON'u frontend state'ine çevirir |
| Hata Yönetimi | `SeferMedApp.jsx` | `try/catch` + `error` state'i + UI'da gösterim |
| Loading | `SeferMedApp.jsx` | `isAnalyzing` state'i ile loading UI'ı |

**Veri akışı çalışır durumda:** Dosya seç → FormData → fetch → proxy → backend → Groq AI → JSON → mapper → UI kartları.

### `lab-sefer-med-frontend/` — ❌ API Entegrasyonu Yok (UI Prototipi)

| Katman | Durum |
|--------|-------|
| API Çağrısı | **0 adet `fetch()`/`axios()` çağrısı** — hiçbir HTTP isteği yok |
| Proxy | **Yok** — `next.config.mjs` tamamen boş (`{}`) |
| Veri Dönüşümü | **Yok** — backend'den veri gelmediği için mappers dosyası yok |
| Hata Yönetimi | **Yok** — `try/catch`, error boundary, hata state'i bulunmaz |
| Loading | **Yok** — loading state'i tanımlı değil |

**Tüm veri alanları placeholder:** `"-"`, `"Backend'den bekleniyor"`, `"Belge analiz ediliyor..."` gibi statik metinler. Butonlar `disabled` durumda.

---

## 3. State Yönetimi Karşılaştırması

### `frontend/` — Sade ama İşlevsel

| State | Adet | Kapsam |
|-------|------|--------|
| `useState` | ~14 adet | Dosya, analiz, hata, loading, model seçimi, workflow aşaması |
| Yapı | Tek bileşende toplanmış ama anlaşılır | |

### `lab-sefer-med-frontend/` — Daha Kapsamlı Ama Dağınık

| State | Adet | Kapsam |
|-------|------|--------|
| `useState` | ~28 adet | Tab yönetimi, dosya listeleri, model seçimi, publish ayarları, view mode, vs. |
| Yapı | Tek bileşende 28 state — yönetimi zor | |

**Not:** İkisi de harici state kütüphanesi (Redux/Zustand/Context) kullanmıyor.

---

## 4. İş Akışı (Workflow) Karşılaştırması

### `frontend/` — 4 Aşama

```
Discover → Design → Execute → Publish
```

- Navigasyon serbest (her aşamaya tıklanabilir)
- Discover aşaması **gerçek AI analizi** yapar
- Design/Execute/Publish statik prototiptir

### `lab-sefer-med-frontend/` — 5 Aşama (Kilitli Navigasyon)

```
Discover → Dataset → Design → Execute → Publish
```

- **Kilitli navigasyon:** Design için dataset gerekli, Execute için dataset + model gerekli
- Dataset aşaması ayrı bir ekran (frontend`te yok)
- **Hiçbir aşama çalışmaz** — hepsi mock veri
- 3 farklı veri kaynağı: Article (PDF/DOCX/TXT), Manual (CSV/JSON/XLSX), Synthetic (UI butonu)

---

## 5. Kod Modülerliği ve Bakım

| Kriter | `frontend/` | `lab-sefer-med-frontend/` |
|--------|-------------|---------------------------|
| Bileşenler ayrı dosyalarda mı? | Kısmen (`components/SeferMedApp.jsx` + `lib/`) | Hayır (hepsi `page.jsx`) |
| API katmanı ayrılmış mı? | ✅ `lib/api.js` + `lib/mappers.js` | ❌ Yok |
| CSS boyutu | ~1.521 satır (yönetilebilir) | ~4.419 satır (büyük, tek dosya) |
| Ek bağımlılık | Yok | Google Fonts CDN (Inter + Material Symbols) |
| TypeScript | Yok | Yok |

---

## 6. Rails API-Only Backend Entegrasyonuna Hazırlık

### `frontend/` — ✅ Integrasyona HAZIR

```
Yapılması gereken: HİÇBİR ŞEY
```

- ✅ Proxy zaten `localhost:3001`'e ayarlı
- ✅ `api.js` zaten `POST /api/analyze-article` çağırıyor
- ✅ Rails'te de aynı route var (`post "api/analyze-article"`)
- ✅ `mappers.js` zaten field mapping'i yapıyor
- ✅ Hata yönetimi ve loading state'i mevcut
- ✅ Response JSON shape'i birebir aynı

**Cutover için gereken:** Rails server'ı port 3001'de başlatmak (`rails s -p 3001`), Next.js backend'i durdurmak.

### `lab-sefer-med-frontend/` — ❌ Integrasyon İçin EKSİK

```
Yapılması gereken adımlar:
```

| # | Yapılması Gereken | Sebep |
|---|-------------------|-------|
| 1 | `next.config.mjs`'ye proxy ekle | Şu an boş, API çağrıları backend'e ulaşmaz |
| 2 | `lib/api.js` oluştur | `fetch("/api/analyze-article")` ile dosya gönderecek kod yok |
| 3 | `lib/mappers.js` oluştur | Backend response'unu frontend state'ine çevirecek fonksiyon yok |
| 4 | API çağrısı ekle | `handleAnalyze` benzeri buton handler'ı yazılmalı |
| 5 | Hata yönetimi ekle | `try/catch`, hata state'i, UI'da gösterim |
| 6 | Loading state'i ekle | Analiz sırasında kullanıcıya geri bildirim |
| 7 | State yapısını API'ye uygun hale getir | Mevcut state'ler backend response'uyla uyumlu değil |
| 8 | Tüm placeholder verileri kaldır | `"-"`, `"Backend'den bekleniyor"` gibi sabit metinler |
| 9 | CSS'i böl/göç et | 4.419 satırlık globals.css'i parçalamak gerekebilir |

**Tahmini iş yükü:** Orta-ileri seviye. Prototipten gerçek uygulamaya geçiş.

---

## 7. Özellik Bazında Farklar

| Özellik | `frontend/` | `lab-sefer-med-frontend/` |
|---------|-------------|---------------------------|
| Dosya yükleme | ✅ PDF/DOCX/TXT (dropzone) | ✅ PDF/DOCX/TXT + CSV/JSON/XLSX |
| Sentetik veri üretimi | ❌ Yok | ✅ UI butonu (mock) |
| Dataset görüntüleme | ❌ Yok | ✅ DatasetView ekranı (kalite metrikleri, özet) |
| Model seçimi | ✅ 6 model kartı | ✅ Model kartları + arama filtresi |
| Hiperparametre | ✅ Segmentation/validation | ✅ Advanced options paneli |
| Pipeline görseli | ✅ 4 adımlı pipeline | ✅ 5 adımlı pipeline |
| Learning curve | ✅ SVG chart | ✅ CSS chart |
| ROC eğrisi | ✅ SVG chart | ✅ CSS chart |
| Confusion matrix | ✅ SVG chart | ✅ CSS chart |
| Rapor taslağı | ✅ JAMA formatı | ✅ JAMA formatı |
| AI Co-Pilot sohbet | ✅ CoPilotCard | ✅ CoPilotTips (daha basit) |
| Workflow stepper | ✅ Sidebar navigasyon | ✅ Header stepper |
| Son yüklenenler | ✅ RecentUploadsCard | ❌ Yok |
| Kullanım kılavuzu | ✅ HowItWorksCard | ❌ Yok |
| Erişilebilirlik (a11y) | ❌ Belirgin değil | ✅ skip-link, aria, rol, sr-only |
| Material Symbols | ❌ Inline SVG | ✅ CDN'den yükleniyor |
| Inter font | ❌ Sistem fontu | ✅ Google Fonts CDN |

---

## 8. Sonuç ve Öneri

### Hangi frontend Rails backend'e geçişe daha hazır?

**`frontend/`** — Açık ara. Zaten çalışan bir API entegrasyonu var, proxy ayarları tam, mapper katmanı mevcut. Rails backend port 3001'de başlatıldığı anda cutover yapılabilir.

**`lab-sefer-med-frontend/`** — UI açısından daha gelişmiş (5 aşamalı workflow, Material icons, daha fazla state, dataset yönetimi, CSV/JSON desteği, erişilebilirlik) ama **backend bağlantısı sıfır**. Gerçek bir uygulamaya dönüşmesi için ciddi bir API entegrasyonu gerekiyor.

### Strateji Önerisi

Kısa vadede `frontend/`'i kullanmaya devam et, `lab-sefer-med-frontend/`'deki gelişmiş UI özelliklerini (dataset ekranı, arama, CSV yükleme, a11y) ihtiyaç oldukça `frontend/`'e taşı. `lab-sefer-med-frontend/` şu an "UI tasarım referansı" olarak değerli ama canlıya çıkacak bir uygulama değil.
