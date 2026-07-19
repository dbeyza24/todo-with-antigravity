#!/usr/bin/env bash
# Node-RED Todo API Test Scripti (Bash/curl)
# Kullanim: bash api.test.sh [http://localhost:1880]

BASE=${1:-"http://localhost:1880"}
PASS=0; FAIL=0; CID=""

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

pass() { echo -e "  ${GREEN}[PASS]${NC} $1"; ((PASS++)); }
fail() { echo -e "  ${RED}[FAIL]${NC} $1 — $2"; ((FAIL++)); }

req() {
  local method=$1 path=$2 body=$3
  if [ -n "$body" ]; then
    curl -s -X "$method" "$BASE$path" -H "Content-Type: application/json" -d "$body"
  else
    curl -s -X "$method" "$BASE$path" -H "Content-Type: application/json"
  fi
}

echo -e "\n${CYAN}======================================"
echo "  Node-RED Todo API Test (Bash)"
echo "  Hedef: $BASE"
echo -e "======================================${NC}\n"

# 1. GET /api/todos
echo -e "${YELLOW}[1] GET /api/todos${NC}"
R=$(req GET /api/todos)
echo "$R" | grep -q '"success":true' && pass "200 success:true" || fail "success bekleniyor" "$R"

# 2. POST - gecerli
echo -e "\n${YELLOW}[2] POST /api/todos - yeni gorev${NC}"
R=$(req POST /api/todos '{"title":"Test Gorevi","description":"Aciklama","priority":"high","status":"pending"}')
echo "$R" | grep -q '"success":true' && pass "Gorev eklendi" || fail "Ekleme hatasi" "$R"

# 3. POST - bos baslik
echo -e "\n${YELLOW}[3] POST - bos baslik (hata bekleniyor)${NC}"
R=$(req POST /api/todos '{"title":"","description":"test"}')
echo "$R" | grep -q '"success":false' && pass "400 hatasi alindi" || fail "Hata bekleniyor" "$R"

# 4. GET - liste
echo -e "\n${YELLOW}[4] GET - gorev listede${NC}"
R=$(req GET /api/todos)
echo "$R" | grep -q '"count":' && pass "count alani mevcut" || fail "count eksik" "$R"
CID=$(echo "$R" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
echo "     ID: $CID"

# 5. PUT - guncelle
echo -e "\n${YELLOW}[5] PUT /api/todos/$CID${NC}"
R=$(req PUT /api/todos/$CID '{"title":"Guncellenmis","description":"Yeni","priority":"medium","status":"in_progress"}')
echo "$R" | grep -q '"success":true' && pass "Guncelleme basarili" || fail "Guncelleme hatasi" "$R"

# 6. PATCH toggle
echo -e "\n${YELLOW}[6] PATCH /api/todos/$CID/toggle${NC}"
R=$(req PATCH /api/todos/$CID/toggle)
echo "$R" | grep -q '"success":true' && pass "Toggle basarili" || fail "Toggle hatasi" "$R"

# 7. DELETE
echo -e "\n${YELLOW}[7] DELETE /api/todos/$CID${NC}"
R=$(req DELETE /api/todos/$CID)
echo "$R" | grep -q '"success":true' && pass "Silme basarili" || fail "Silme hatasi" "$R"

# 8. Gecersiz ID
echo -e "\n${YELLOW}[8] PUT gecersiz ID (99999)${NC}"
R=$(req PUT /api/todos/99999 '{"title":"x","priority":"low","status":"pending"}')
echo "$R" | grep -q '"success":false' && pass "Hata alindi" || fail "Hata bekleniyor" "$R"

TOTAL=$((PASS+FAIL))
echo -e "\n${CYAN}======================================"
if [ $FAIL -eq 0 ]; then
  echo -e "  ${GREEN}SONUC: $PASS/$TOTAL test gecti${NC}"
else
  echo -e "  ${YELLOW}SONUC: $PASS/$TOTAL gecti, $FAIL basarisiz${NC}"
fi
echo -e "${CYAN}======================================${NC}\n"

# Rapor
cat > "$(dirname "$0")/test-results.md" <<EOF
# Test Sonuclari — $(date '+%Y-%m-%d %H:%M:%S')

- Toplam : $TOTAL
- Gecen  : $PASS
- Basarisiz: $FAIL
- Hedef  : $BASE
EOF
echo "Rapor: tests/test-results.md"
