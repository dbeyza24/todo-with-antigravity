# Node-RED Todo Uygulaması — Başlangıç Planı

> **Oluşturulma Tarihi:** 2026-07-19  
> **Proje:** Todo_Node-Red  
> **Teknoloji Yığını:** Node-RED · SQLite · Bootstrap 5 · Vanilla JS

---

## 1. Proje Genel Bakış

Bu proje, Node-RED akış tabanlı programlama platformu üzerinde geliştirilecek tam işlevli bir **Todo (Yapılacaklar) Yönetim Uygulaması**dır. Uygulama; görev ekleme, listeleme, güncelleme, tamamlama işaretleme ve silme (CRUD) işlemlerini destekleyecektir.

### Hedefler
- Node-RED'i hem **HTML sunum katmanı** hem de **RESTful API katmanı** olarak kullanmak
- Tüm HTML sayfalar Node-RED **Template düğümleri** aracılığıyla sunulacak (harici statik dosya yok)
- SQLite veritabanı ile kalıcı veri depolama sağlamak
- Bootstrap 5 ile modern ve duyarlı (responsive) bir web arayüzü sunmak

---

## 2. Teknoloji Seçimleri

| Katman | Teknoloji | Gerekçe |
|--------|-----------|---------|
| **Platform** | Node-RED v3+ | Akış tabanlı, görsel programlama; hem HTML hem API sunumu |
| **Veritabanı** | SQLite (`node-red-node-sqlite`) | Hafif, sunucusuz, kurulumu kolay |
| **HTML Sunumu** | Node-RED Template Düğümü | Tüm sayfalar Node-RED akışından render edilir |
| **CSS Çerçevesi** | Bootstrap 5 (CDN) | Hızlı, duyarlı bileşenler; CDN ile ekstra bağımlılık yok |
| **Frontend JS** | Vanilla JS (fetch API) | Harici framework gerektirmez; Bootstrap ile yeterli |
| **API** | Node-RED HTTP-in / HTTP-response düğümleri | RESTful endpoint oluşturma |

---

## 3. Sistem Mimarisi

```
┌─────────────────────────────────────────────────────────────┐
│                       İstemci (Browser)                      │
│                                                              │
│   GET /          → HTML sayfası (Bootstrap 5 + Vanilla JS)  │
│   fetch() çağrısı → /api/* endpoint'lerine JSON istekleri   │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTP
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    Node-RED Sunucusu (:1880)                 │
│                                                              │
│   ┌─── Sayfa Katmanı (Template Düğümleri) ──────────────┐   │
│   │  GET /        → Template → index.html (Bootstrap)   │   │
│   └────────────────────────────────────────────────────-┘   │
│                                                              │
│   ┌─── API Katmanı (HTTP-in + Function + SQLite) ───────┐   │
│   │  GET    /api/todos        → Tüm görevleri listele   │   │
│   │  POST   /api/todos        → Yeni görev ekle         │   │
│   │  PUT    /api/todos/:id    → Görev güncelle          │   │
│   │  DELETE /api/todos/:id    → Görev sil               │   │
│   │  PATCH  /api/todos/:id/toggle → Durum değiştir      │   │
│   └─────────────────────────────────────────────────────┘   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    SQLite Veritabanı                         │
│   todos.db                                                   │
│   Tablo: todos                                               │
│   (id, title, description, priority, status,                 │
│    created_at, updated_at, due_date)                         │
└─────────────────────────────────────────────────────────────┘
```

---

## 4. Veritabanı Tasarımı

### `todos` Tablosu

```sql
CREATE TABLE IF NOT EXISTS todos (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    title       TEXT    NOT NULL,
    description TEXT    DEFAULT '',
    priority    TEXT    DEFAULT 'medium',  -- 'low' | 'medium' | 'high'
    status      TEXT    DEFAULT 'pending', -- 'pending' | 'in_progress' | 'done'
    due_date    TEXT    DEFAULT NULL,      -- ISO 8601 tarih formatı
    created_at  TEXT    DEFAULT (datetime('now')),
    updated_at  TEXT    DEFAULT (datetime('now'))
);
```

### Örnek Veri Akışı (JSON)

```json
{
  "id": 1,
  "title": "Node-RED öğren",
  "description": "Akış tabanlı programlamayı araştır",
  "priority": "high",
  "status": "in_progress",
  "due_date": "2026-07-25",
  "created_at": "2026-07-19T12:00:00",
  "updated_at": "2026-07-19T12:00:00"
}
```

---

## 5. Node-RED Akış Yapısı

### 5.1 Ana Akışlar (Flows)

#### **Flow 1: Ana Sayfa (HTML Sunumu)**
```
[HTTP-in: GET /]
    └──► [Template: index.html (Bootstrap 5 + Vanilla JS gömülü)]
    └──► [HTTP Response: 200, text/html]
```
> 💡 Template düğümü, Bootstrap CDN bağlantısı ve tüm HTML/JS içeriğini
> Node-RED akışı içinde barındırır. Harici dosya sunucusu gerekmez.

#### **Flow 2: API — GET /api/todos**
```
[HTTP-in: GET /api/todos]
    └──► [Function: SQL Hazırla]
    └──► [SQLite: SELECT * FROM todos ORDER BY created_at DESC]
    └──► [Function: JSON Formatla + CORS Header]
    └──► [HTTP Response: 200, application/json]
```

#### **Flow 3: API — POST /api/todos**
```
[HTTP-in: POST /api/todos]
    └──► [Function: Doğrula & SQL Hazırla]
         ├── (Hata) ──► [HTTP Response: 400, hata mesajı]
         └── (OK)   ──► [SQLite: INSERT INTO todos]
                        └──► [Function: JSON Formatla]
                        └──► [HTTP Response: 201, application/json]
```

#### **Flow 4: API — PUT /api/todos/:id**
```
[HTTP-in: PUT /api/todos/:id]
    └──► [Function: Doğrula & SQL Hazırla]
         ├── (Hata) ──► [HTTP Response: 400]
         └── (OK)   ──► [SQLite: UPDATE todos SET ... WHERE id=?]
                        └──► [Function: JSON Formatla]
                        └──► [HTTP Response: 200, application/json]
```

#### **Flow 5: API — DELETE /api/todos/:id**
```
[HTTP-in: DELETE /api/todos/:id]
    └──► [Function: SQL Hazırla]
    └──► [SQLite: DELETE FROM todos WHERE id=?]
    └──► [Function: JSON Formatla]
    └──► [HTTP Response: 200, application/json]
```

#### **Flow 6: API — PATCH /api/todos/:id/toggle**
```
[HTTP-in: PATCH /api/todos/:id/toggle]
    └──► [SQLite: SELECT status FROM todos WHERE id=?]
    └──► [Function: Yeni durumu hesapla (pending→done / done→pending)]
    └──► [SQLite: UPDATE todos SET status=? WHERE id=?]
    └──► [Function: JSON Formatla]
    └──► [HTTP Response: 200, application/json]
```

#### **Flow 7: Veritabanı Başlatma (Inject)**
```
[Inject: Başlangıçta Otomatik Çalış (once after 0.1s)]
    └──► [Function: CREATE TABLE SQL]
    └──► [SQLite: Tablo Oluştur]
    └──► [Debug: "DB hazır"]
```

---

## 6. Dosya Yapısı

```
Todo_Node-Red/
│
├── docs/
│   └── initplan.md              ← Bu dosya
│
├── nodered/                     ← Node-RED proje dizini (ana kaynak)
│   ├── flows.json               ← Tüm Node-RED akışları (flows)
│   ├── settings.js              ← Node-RED yapılandırması
│   ├── package.json             ← node-red-node-sqlite bağımlılığı
│   └── data/
│       └── todos.db             ← SQLite veritabanı (çalışma zamanında oluşur)
│
├── tests/
│   ├── api.test.sh              ← curl tabanlı API test scripti (Bash)
│   ├── api.test.ps1             ← PowerShell tabanlı API test scripti (Windows)
│   └── test-results.md         ← Test çıktı raporu (otomatik oluşur)
│
└── README.md                    ← Kurulum ve çalıştırma talimatları
```

> [!IMPORTANT]
> HTML içeriği (Bootstrap 5 dahil) Node-RED **Template** düğümlerine gömülüdür.
> `public/` veya harici bir dosya sunucusuna gerek yoktur.
> Tüm kaynak kod `nodered/flows.json` içinde yer alır.

---

## 7. Kullanıcı Arayüzü Tasarımı

### 7.1 Özellikler
- **Bootstrap 5** — Grid sistemi, Modal, Badge, Card, Toast bileşenleri
- **Dark mode** — Bootstrap `data-bs-theme="dark"` + özel CSS değişkenleri
- **Duyarlı tasarım** — Bootstrap breakpoint'leri ile mobil/tablet/masaüstü uyumlu
- **Animasyonlar** — Bootstrap animate + CSS transition ile smooth geçişler
- **Öncelik renkleri** — Bootstrap `badge-danger` (yüksek), `badge-warning` (orta), `badge-success` (düşük)
- **Durum filtreleme** — Bootstrap Nav/Tabs ile Tümü / Bekleyen / Devam Eden / Tamamlandı
- **Modal Form** — Bootstrap Modal ile görev ekleme/düzenleme formu
- **Arama** — Bootstrap Input Group ile başlık ve açıklamaya göre anlık arama
- **Toast Bildirimleri** — İşlem sonrası Bootstrap Toast ile kullanıcı bildirimleri

### 7.2 Sayfa Bileşenleri

```
┌────────────────────────────────────────────┐
│  🗒️  Todo Yöneticisi          [+ Yeni Görev]│
├────────────────────────────────────────────┤
│  [Tümü] [Bekleyen] [Devam Eden] [Tamamlandı]│
│  🔍 Ara...                      [Sırala ▾] │
├────────────────────────────────────────────┤
│  ☐  Görev Başlığı             [!Yüksek]    │
│     Kısa açıklama...      Son: 25 Tem 2026 │
│                           [Düzenle] [Sil]  │
├────────────────────────────────────────────┤
│  ☑  Tamamlanan Görev          [Düşük]      │
│     ~~açıklama~~                           │
└────────────────────────────────────────────┘
```

---

## 8. API Sözleşmesi (Contract)

### GET `/api/todos`
**Yanıt:**
```json
{
  "success": true,
  "data": [ { todo nesnesi }, ... ],
  "count": 5
}
```

### POST `/api/todos`
**Gövde:**
```json
{
  "title": "Görev başlığı",
  "description": "Açıklama (isteğe bağlı)",
  "priority": "high",
  "due_date": "2026-07-30"
}
```
**Yanıt:** `201 Created` + oluşturulan nesne

### PUT `/api/todos/:id`
**Gövde:** Güncellenecek alanlar (kısmi güncelleme desteklenir)  
**Yanıt:** `200 OK` + güncellenmiş nesne

### DELETE `/api/todos/:id`
**Yanıt:**
```json
{ "success": true, "message": "Görev silindi", "id": 1 }
```

### PATCH `/api/todos/:id/toggle`
**Yanıt:** `200 OK` + güncellenmiş durum

---

## 9. Gerekli Node-RED Paketleri

| Paket | Amaç | Kurulum |
|-------|------|---------|
| `node-red` | Ana platform | `npm install -g node-red` |
| `node-red-node-sqlite` | SQLite entegrasyonu | Palette Manager'dan |

> **Not:** `node-red-node-sqlite` paketi Node-RED Palette Manager üzerinden veya  
> `~/.node-red/` dizininde `npm install node-red-node-sqlite` komutuyla kurulabilir.

---

## 10. Uygulama Adımları (Yol Haritası)

### Faz 1 — Ortam Hazırlığı
- [ ] Node-RED kurulumu ve çalıştırılması
- [ ] `node-red-node-sqlite` paketinin kurulumu
- [ ] Proje klasör yapısının oluşturulması

### Faz 2 — Veritabanı Katmanı
- [ ] SQLite veritabanı bağlantısının yapılandırılması
- [ ] Tablo oluşturma akışının yazılması (Inject → SQLite)
- [ ] Bağlantının test edilmesi

### Faz 3 — API Katmanı
- [ ] GET /api/todos akışı
- [ ] POST /api/todos akışı
- [ ] PUT /api/todos/:id akışı
- [ ] DELETE /api/todos/:id akışı
- [ ] PATCH /api/todos/:id/toggle akışı
- [ ] Hata yönetimi ve doğrulama (validation)
- [ ] CORS başlıklarının eklenmesi

### Faz 4 — Frontend (Node-RED Template Düğümü)
- [ ] Bootstrap 5 CDN bağlantısı ve temel HTML iskelet yapısı — Template düğümüne ekleme
- [ ] Bootstrap dark mode (`data-bs-theme="dark"`) ve özel CSS değişkenleri
- [ ] Bootstrap Card bileşeni ile todo listesi
- [ ] Bootstrap Modal ile görev ekleme/düzenleme formu
- [ ] Bootstrap Nav/Tabs ile durum filtreleme sekmeleri
- [ ] Bootstrap Input Group ile arama kutusu
- [ ] Bootstrap Toast ile başarı/hata bildirimleri
- [ ] Vanilla JS `app.js` bloğu — fetch API ile CRUD işlemleri
- [ ] Client-side form doğrulama (Bootstrap validation sınıfları)

### Faz 5 — Test Scriptleri & Doğrulama

#### 5.1 API Test Scriptleri
- [ ] `tests/api.test.ps1` — PowerShell test scripti oluştur
  - [ ] `Test-GetAllTodos` — GET /api/todos → 200 + dizi döner
  - [ ] `Test-CreateTodo` — POST /api/todos → 201 + id alanı var
  - [ ] `Test-CreateTodoValidation` — Boş title ile POST → 400 döner
  - [ ] `Test-UpdateTodo` — PUT /api/todos/:id → 200 + güncellenen alan doğru
  - [ ] `Test-ToggleTodo` — PATCH /api/todos/:id/toggle → durum değişiyor
  - [ ] `Test-DeleteTodo` — DELETE /api/todos/:id → 200 + tekrar GET → 404
  - [ ] `Test-NotFound` — Geçersiz ID ile GET → 404 döner
  - [ ] Tüm testler için renk kodlu `PASS / FAIL` çıktısı
  - [ ] Özet raporu → `tests/test-results.md` dosyasına yaz

- [ ] `tests/api.test.sh` — Bash/curl test scripti (Linux/Mac uyumlu)

#### 5.2 Entegrasyon & UI Testleri
- [ ] Browser'da `http://localhost:1880/` açılıyor mu?
- [ ] Sayfa yüklendiğinde todo listesi görünüyor mu?
- [ ] Görev ekleme modal'ı açılıp kapanıyor mu?
- [ ] Yeni görev eklenince liste güncelleniyor mu?
- [ ] Toggle (tamamlandı işareti) çalışıyor mu?
- [ ] Silme işlemi onay sonrası gerçekleşiyor mu?
- [ ] Filtreleme sekmeleri doğru sonuç gösteriyor mu?
- [ ] Arama kutusu anlık çalışıyor mu?

#### 5.3 Hata Senaryoları
- [ ] Boş title ile form gönderme — client-side engel + 400 yanıtı
- [ ] Geçersiz todo ID ile istek — 404 yanıtı
- [ ] Node-RED yeniden başlatıldığında veri korunuyor mu?
- [ ] Çok sayıda todo (50+) ile performans testi

#### 5.4 Test Scripti Çalıştırma Komutu
```powershell
# Node-RED çalışırken (port 1880) aşağıdaki komutu çalıştır:
cd tests
pwsh -File api.test.ps1 -BaseUrl "http://localhost:1880"
```

### Faz 6 — Dokümantasyon
- [ ] `README.md` yazımı (kurulum, çalıştırma, özellikler)
- [ ] `nodered/flows.json` son halini kaydet ve depoya ekle
- [ ] `tests/test-results.md` son test çıktısını güncelle

---

## 11. Önemli Notlar & Riskler

> [!IMPORTANT]
> Node-RED varsayılan olarak `1880` portunda çalışır.  
> HTML sayfalar Template düğümleriyle sunulduğundan `httpStatic` ayarına gerek **yoktur**.
> Node-RED'i `nodered/` dizininde başlatmak için: `node-red -u ./nodered`

> [!WARNING]
> SQLite düğümü, veritabanı dosya yolunu mutlak yol olarak alır.  
> Windows'ta yol ayırıcısı olarak `\\` veya `/` kullanılabilir; proje boyunca tutarlı olunmalıdır.

> [!NOTE]
> Güvenlik: Bu uygulama yerel geliştirme ortamı içindir.  
> Üretim ortamı için kimlik doğrulama (auth) ve HTTPS eklenmelidir.

---

## 12. Başarı Kriterleri

- ✅ Görev ekleme, listeleme, güncelleme ve silme çalışıyor
- ✅ Veriler yeniden başlatmadan sonra da korunuyor (SQLite)
- ✅ Arayüz Bootstrap 5 ile mobil ve masaüstünde düzgün görünüyor
- ✅ Filtreleme ve arama özellikleri çalışıyor
- ✅ Tüm API testleri `tests/api.test.ps1` ile **PASS** sonucu veriyor
- ✅ Tüm HTML içerik Node-RED Template düğümlerinde barınıyor
- ✅ Node-RED akışları `nodered/flows.json` olarak kaydedilmiş
- ✅ README ile proje `node-red -u ./nodered` komutuyla başka bir makinede ayağa kalkıyor

---

*Bu plan, projenin ilk versiyonu için hazırlanmıştır. Geliştirme sürecinde güncellenebilir.*
