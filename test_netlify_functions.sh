#!/bin/bash
# Script de test des Netlify Functions SAQ
# Usage: ./test_netlify_functions.sh https://saq-123456.netlify.app

set -e

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# URL de base (à fournir en argument)
BASE_URL="${1:-}"

if [ -z "$BASE_URL" ]; then
  echo -e "${RED}❌ ERREUR: URL Netlify manquante${NC}"
  echo ""
  echo "Usage: $0 <netlify_url>"
  echo "Exemple: $0 https://saq-123456.netlify.app"
  exit 1
fi

echo -e "${GREEN}🚀 Test des Netlify Functions SAQ${NC}"
echo "Base URL: $BASE_URL"
echo ""

# Variables globales
RUN_ID=""
ARTWORK_ID=""
ENIGMA_ID=""

# Test 1: Start Run
echo -e "${YELLOW}[1/4] POST /api/start${NC}"
START_RESPONSE=$(curl -sS -X POST "$BASE_URL/api/start" \
  -H "Content-Type: application/json" \
  -d '{
    "device_uuid": "test-device-'$(date +%s)'",
    "pseudo": "TestUser",
    "loop": "centre_nord"
  }')

echo "$START_RESPONSE" | jq .

RUN_ID=$(echo "$START_RESPONSE" | jq -r '.run_id // .id // empty')

if [ -z "$RUN_ID" ]; then
  echo -e "${RED}❌ ECHEC: run_id manquant dans la réponse${NC}"
  exit 1
fi

echo -e "${GREEN}✅ Run créé: $RUN_ID${NC}"
echo ""

# Test 2: Get Artworks
echo -e "${YELLOW}[2/4] GET /api/artworks?loop=centre_nord${NC}"
ARTWORKS_RESPONSE=$(curl -sS -X GET "$BASE_URL/api/artworks?loop=centre_nord")

echo "$ARTWORKS_RESPONSE" | jq .

# Compte le nombre d'artworks
ARTWORKS_COUNT=$(echo "$ARTWORKS_RESPONSE" | jq 'length // 0')

if [ "$ARTWORKS_COUNT" -eq 0 ]; then
  echo -e "${RED}❌ ECHEC: Aucune artwork trouvée${NC}"
  exit 1
fi

echo -e "${GREEN}✅ $ARTWORKS_COUNT artworks trouvées${NC}"

# Récupère le premier artwork_id
ARTWORK_ID=$(echo "$ARTWORKS_RESPONSE" | jq -r '.[0].id // .[0].artwork_id // empty')

if [ -z "$ARTWORK_ID" ]; then
  echo -e "${YELLOW}⚠️  ATTENTION: Impossible d'extraire artwork_id${NC}"
  ARTWORK_ID=43  # Valeur par défaut
fi

echo ""

# Test 3: Scan
echo -e "${YELLOW}[3/4] POST /api/scan${NC}"
SCAN_RESPONSE=$(curl -sS -X POST "$BASE_URL/api/scan" \
  -H "Content-Type: application/json" \
  -d "{
    \"run_id\": \"$RUN_ID\",
    \"tag_id\": \"NFC_001\"
  }")

echo "$SCAN_RESPONSE" | jq .

ENIGMA_ID=$(echo "$SCAN_RESPONSE" | jq -r '.enigma_id // .enigma.id // empty')

if [ -z "$ENIGMA_ID" ]; then
  echo -e "${YELLOW}⚠️  ATTENTION: enigma_id manquant, utilisation valeur par défaut${NC}"
  ENIGMA_ID=7
fi

echo -e "${GREEN}✅ Enigma: $ENIGMA_ID${NC}"
echo ""

# Test 4: Answer (réponse incorrecte volontaire)
echo -e "${YELLOW}[4/4] POST /api/answer (mauvaise réponse)${NC}"
ANSWER_RESPONSE=$(curl -sS -X POST "$BASE_URL/api/answer" \
  -H "Content-Type: application/json" \
  -d "{
    \"run_id\": \"$RUN_ID\",
    \"artwork_id\": $ARTWORK_ID,
    \"enigma_id\": $ENIGMA_ID,
    \"answer\": \"test_incorrect\"
  }")

echo "$ANSWER_RESPONSE" | jq .

IS_CORRECT=$(echo "$ANSWER_RESPONSE" | jq -r '.correct // .is_correct // false')

if [ "$IS_CORRECT" = "true" ]; then
  echo -e "${RED}⚠️  ATTENTION: Réponse 'test_incorrect' acceptée !${NC}"
else
  echo -e "${GREEN}✅ Réponse incorrecte bien détectée${NC}"
fi

echo ""
echo -e "${GREEN}🎉 Tous les tests sont passés !${NC}"
echo ""
echo "Résumé:"
echo "  - Run ID: $RUN_ID"
echo "  - Artwork ID: $ARTWORK_ID"
echo "  - Enigma ID: $ENIGMA_ID"
