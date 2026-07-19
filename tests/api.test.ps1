# Node-RED Todo Uygulamasi — API Test Scripti (PowerShell)
# Kullanim: pwsh -File api.test.ps1 [-BaseUrl "http://localhost:1880"]

param(
    [string]$BaseUrl = "http://localhost:1880"
)

$pass = 0; $fail = 0; $createdId = $null

function Pass($name) {
    Write-Host "  [PASS] $name" -ForegroundColor Green
    $script:pass++
}

function Fail($name, $detail) {
    Write-Host "  [FAIL] $name — $detail" -ForegroundColor Red
    $script:fail++
}

function Req($method, $path, $body = $null) {
    $uri = "$BaseUrl$path"
    $headers = @{ "Content-Type" = "application/json" }
    try {
        if ($body) {
            $json = $body | ConvertTo-Json
            return Invoke-RestMethod -Method $method -Uri $uri -Headers $headers -Body $json -ErrorAction Stop
        } else {
            return Invoke-RestMethod -Method $method -Uri $uri -Headers $headers -ErrorAction Stop
        }
    } catch {
        $sc = $_.Exception.Response.StatusCode.value__
        try {
            $rb = $_.ErrorDetails.Message | ConvertFrom-Json
            return @{ statusCode = $sc; body = $rb }
        } catch {
            return @{ statusCode = $sc; body = $null }
        }
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  Node-RED Todo API Test Scripti" -ForegroundColor Cyan
Write-Host "  Hedef: $BaseUrl" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# ── 1. GET /api/todos (bos liste) ──
Write-Host "[1] GET /api/todos — bos liste" -ForegroundColor Yellow
$r = Req GET "/api/todos"
if ($r.success -eq $true) { Pass "200 ve success:true" } else { Fail "success bekleniyor" $r }
if ($r.count -ge 0) { Pass "count alani mevcut" } else { Fail "count alani eksik" $r }

# ── 2. POST /api/todos — gecerli ──
Write-Host ""
Write-Host "[2] POST /api/todos — yeni gorev" -ForegroundColor Yellow
$r = Req POST "/api/todos" @{ title="Test Gorevi 1"; description="Aciklama"; priority="high"; status="pending" }
if ($r.success -eq $true) { Pass "201 ve success:true" } else { Fail "basari bekleniyor" $r }

# ── 3. POST — bos baslik (hata senaryosu) ──
Write-Host ""
Write-Host "[3] POST /api/todos - bos baslik (400 bekleniyor)" -ForegroundColor Cyan
$r = Req POST "/api/todos" @{ title=""; description="test" }
if ($r.statusCode -eq 400 -or $r.success -eq $false) { Pass "400" } else { Fail "POST bos" "Beklenen 400 gelen: $r" }

# ── 4. GET /api/todos — eklenen gorev gorunsun ──
Write-Host ""
Write-Host "[4] GET /api/todos — gorev listede gorunsun" -ForegroundColor Yellow
$r = Req GET "/api/todos"
if ($r.success -and $r.count -ge 1) { Pass "En az 1 gorev var" } else { Fail "count >= 1 bekleniyor" $r }
$script:createdId = $r.data[0].id
Write-Host "     Olusturulan ID: $createdId" -ForegroundColor Gray

# ── 5. PUT /api/todos/:id — guncelle ──
Write-Host ""
Write-Host "[5] PUT /api/todos/$createdId — guncelle" -ForegroundColor Yellow
$r = Req PUT "/api/todos/$createdId" @{ title="Guncellenmis Gorev"; description="Yeni aciklama"; priority="medium"; status="in_progress" }
if ($r.success -eq $true) { Pass "200 ve success:true" } else { Fail "basari bekleniyor" $r }

# ── 6. GET — guncelleme dogrula ──
Write-Host ""
Write-Host "[6] GET /api/todos — guncelleme dogrula" -ForegroundColor Yellow
$r = Req GET "/api/todos"
$item = $r.data | Where-Object { $_.id -eq $createdId } | Select-Object -First 1
if ($item -and $item.title -eq "Guncellenmis Gorev") { Pass "Baslik guncellendi" } else { Fail "Guncelleme yansimiyor" $item }
if ($item -and $item.status -eq "in_progress") { Pass "Durum guncellendi" } else { Fail "Durum guncellenmedi" $item }

# ── 7. PATCH toggle ──
Write-Host ""
Write-Host "[7] PATCH /api/todos/$createdId/toggle — durum degistir" -ForegroundColor Yellow
$r = Req PATCH "/api/todos/$createdId/toggle"
if ($r.success -eq $true) { Pass "Toggle basarili" } else { Fail "Toggle hatasi" $r }
$r2 = Req GET "/api/todos"
$item2 = $r2.data | Where-Object { $_.id -eq $createdId } | Select-Object -First 1
if ($item2 -and $item2.status -eq "done") { Pass "Status 'done' oldu" } else { Fail "Status 'done' bekleniyor" $item2 }

# ── 8. DELETE ──
Write-Host ""
Write-Host "[8] DELETE /api/todos/$createdId — sil" -ForegroundColor Yellow
$r = Req DELETE "/api/todos/$createdId"
if ($r.success -eq $true) { Pass "Silme basarili" } else { Fail "Silme hatasi" $r }

# ── 9. DELETE tekrar — kayit yok ──
Write-Host ""
Write-Host "[9] GET /api/todos — silinen gorev yok" -ForegroundColor Yellow
$r = Req GET "/api/todos"
$gone = $r.data | Where-Object { $_.id -eq $createdId }
if (-not $gone) { Pass "Silinen kayit listede yok" } else { Fail "Silinen kayit hala listede!" $gone }

# ── 10. Gecersiz ID ──
Write-Host ""
Write-Host "[10] PUT /api/todos/99999 — gecersiz ID" -ForegroundColor Yellow
$r = Req PUT "/api/todos/99999" @{ title="test"; priority="low"; status="pending" }
if ($r.statusCode -eq 400 -or $r.success -eq $false) { Pass "400/hata alindi" } else { Fail "Hata bekleniyor" $r }

# ── OZET ──
Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
$total = $pass + $fail
Write-Host "  SONUC: $pass/$total test gecti" -ForegroundColor $(if ($fail -eq 0) { "Green" } else { "Yellow" })
if ($fail -gt 0) { Write-Host "  $fail test BASARISIZ" -ForegroundColor Red }
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Rapor dosyasina yaz
$report = @"
# Test Sonuclari — $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

- Toplam: $total
- Gecen : $pass
- Kalan : $fail
- Hedef : $BaseUrl
"@
$report | Out-File -FilePath "$PSScriptRoot/test-results.md" -Encoding UTF8
Write-Host "Rapor: tests/test-results.md" -ForegroundColor Gray
