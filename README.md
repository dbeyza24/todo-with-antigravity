# Node-RED Todo Uygulamasi

Node-RED ile gelistirilmis, SQLite veritabani kullanan tam islevli Todo yonetim uygulamasi.

## Ozellikler

- **Bootstrap 5 Dark Mode** arayuzu — glassmorphism karti, smooth animasyonlar
- **Tam CRUD** — Ekle, listele, guncelle, sil
- **Oncelik seviyeleri** — Yuksek / Orta / Dusuk (renkli badge)
- **Durum takibi** — Bekleyen / Devam Eden / Tamamlandi
- **Filtreleme & Arama** — Anlık arama + sekme filtresi
- **Siralama** — Tarih, oncelik, alfabetik, son tarih
- **Son tarih uyarisi** — Gecmis tarihler kirmizi, yaklasan sari
- **Bootstrap Toast bildirimleri**
- **SQLite** ile kalici veri depolama

## Mimari

```
Browser
  │ GET /          → HTML (Bootstrap 5) — Node-RED Template Dugumu
  │ fetch /api/*   → JSON REST API — Node-RED HTTP-in Dugumu
  ▼
Node-RED (:1880)
  ├── Sayfa: GET / → Template → HTML Response
  └── API:
      ├── GET    /api/todos
      ├── POST   /api/todos
      ├── PUT    /api/todos/:id
      ├── DELETE /api/todos/:id
      └── PATCH  /api/todos/:id/toggle
  ▼
SQLite (nodered/data/todos.db)
```

## Kurulum

### 1. Node-RED'i Kur (yoksa)

```powershell
npm install -g node-red
```

### 2. SQLite paketini kur

**Yontem A — npm ile (tavsiye edilen):**
```powershell
cd nodered
npm install
```

**Yontem B — Node-RED Palette Manager ile (SSL sorunu varsa):**
1. `node-red -u ./nodered` komutuyla Node-RED'i calistirin
2. Tarayicida `http://localhost:1880/admin` adresine gidin
3. Sag ust menu → **Manage Palette** → **Install** sekmesi
4. `node-red-node-sqlite` aratip yukleyin

> [!IMPORTANT]
> Kurumsal ag / proxy ortaminda SSL sertifika hatasi alabilirsiniz.
> Bu durumda Palette Manager yontemini kullanin veya asagidaki komutu deneyin:
> ```powershell
> npm install --use-system-ca
> ```

### 3. Node-RED'i Calistir

```powershell
# Proje kokunden:
node-red -u ./nodered
```

veya `nodered/` icinden:

```powershell
npm run dev
```

### 4. Uygulamaya Eris

| URL | Aciklama |
|-----|---------|
| `http://localhost:1880/` | **Todo uygulamasi** |
| `http://localhost:1880/admin` | Node-RED Flow Editoru |

> **Not:** Ilk calistirmada Node-RED otomatik olarak SQLite tablosunu olusturur.

## Proje Yapisi

```
Todo_Node-Red/
├── docs/
│   └── initplan.md          ← Planlama belgesi
├── nodered/                 ← Node-RED proje dizini
│   ├── flows.json           ← Tum akislar (HTML + API)
│   ├── settings.js          ← Node-RED yapilandirmasi
│   ├── package.json         ← Bagimlilıklar
│   └── data/
│       └── todos.db         ← SQLite (otomatik olusur)
├── tests/
│   ├── api.test.ps1         ← PowerShell API testleri
│   ├── api.test.sh          ← Bash API testleri
│   └── test-results.md      ← Test raporu
└── README.md
```

## API Referansi

| Method | Endpoint | Aciklama |
|--------|----------|---------|
| `GET` | `/api/todos` | Tum gorevleri getir |
| `POST` | `/api/todos` | Yeni gorev ekle |
| `PUT` | `/api/todos/:id` | Gorevi guncelle |
| `DELETE` | `/api/todos/:id` | Gorevi sil |
| `PATCH` | `/api/todos/:id/toggle` | Durum toggle (pending ↔ done) |

### Ornek Istek

```json
POST /api/todos
{
  "title": "Node-RED ogren",
  "description": "Akis tabanli programlamayı arastir",
  "priority": "high",
  "status": "pending",
  "due_date": "2026-07-30"
}
```

### Ornek Yanit

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Node-RED ogren",
      "description": "Akis tabanli programlamayı arastir",
      "priority": "high",
      "status": "pending",
      "due_date": "2026-07-30",
      "created_at": "2026-07-19 16:00:00",
      "updated_at": "2026-07-19 16:00:00"
    }
  ],
  "count": 1
}
```

## Testleri Calistir

Node-RED calısırken:

```powershell
# Windows (PowerShell)
cd tests
pwsh -File api.test.ps1 -BaseUrl "http://localhost:1880"

# Linux / Mac (Bash)
bash tests/api.test.sh http://localhost:1880
```

## Node-RED Flow Yapisi

| Tab | Icerik |
|-----|--------|
| **DB Baslat** | Inject → CREATE TABLE SQL → SQLite |
| **Sayfalar** | GET / → Template (Bootstrap HTML) → HTTP Response |
| **API** | 5 endpoint: GET, POST, PUT, DELETE, PATCH |
