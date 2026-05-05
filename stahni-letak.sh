#!/bin/bash
set -euo pipefail

UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"

# --- Validace vstupu ---
if [[ -z "${1:-}" ]]; then
    echo "Použití: $0 <URL letáku>"
    echo "Příklad: $0 'https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/'"
    exit 1
fi

LETAK_URL="${1%/}/"
TMP=$(mktemp -d)
trap "rm -rf '$TMP'" EXIT

# --- Stažení hlavní stránky ---
echo "Stahuji informace o letáku..."
curl -s -L -A "$UA" "$LETAK_URL" -o "$TMP/main.html" \
    || { echo "CHYBA: Nelze stáhnout stránku"; exit 2; }
[[ -s "$TMP/main.html" ]] \
    || { echo "CHYBA: Prázdná odpověď serveru"; exit 2; }

# --- Extrakce metadat ---
NAZEV=$(grep -oP '<h1[^>]*>\K[^<]+' "$TMP/main.html" | head -1 | xargs)
[[ -z "$NAZEV" ]] && \
    NAZEV=$(grep -oP '(?<=<title>)[^<]+' "$TMP/main.html" | head -1 | sed 's/ | .*//' | xargs)

OBCHOD=$(echo "$LETAK_URL" | grep -oP 'letakomat\.cz/\K[^/]+')

# ID = poslední 5+ ciferné číslo v URL
LETAK_ID=$(echo "$LETAK_URL" | grep -oP '\d{5,}' | tail -1)
# Fallback: z CDN URL v HTML
[[ -z "$LETAK_ID" ]] && \
    LETAK_ID=$(grep -oP 'leafletscdn\.com[^"]*?/cz/data/\d+/\K\d{5,}' "$TMP/main.html" | head -1)

if [[ -z "$LETAK_ID" ]]; then
    echo "CHYBA: Nepodařilo se zjistit ID letáku z URL ani z HTML"
    exit 3
fi

# Skupina v CDN (např. "15" z /cz/data/15/122782/)
CDN_GROUP=$(grep -oP 'leafletscdn\.com[^"]*?/cz/data/\K\d+' "$TMP/main.html" | head -1)
CDN_GROUP=${CDN_GROUP:-15}

# Data platnosti (první a druhý výskyt DD.MM.YYYY na stránce)
DATUM_OD=$(grep -oP '\d{2}\.\d{2}\.\d{4}' "$TMP/main.html" | head -1)
DATUM_DO=$(grep -oP '\d{2}\.\d{2}\.\d{4}' "$TMP/main.html" | sed -n '2p')

# Počet stran z paginace (?page=N → max N)
CELKEM=$(grep -oP 'page=\K\d+' "$TMP/main.html" | sort -n | tail -1)
CELKEM=${CELKEM:-1}

echo "Leták:  $NAZEV"
echo "ID:     $LETAK_ID | Obchod: $OBCHOD | Stran: $CELKEM | $DATUM_OD – $DATUM_DO"

# --- Výstupní složka ---
DATUM_SLOZKA=$(echo "$DATUM_OD" | tr '.' '-')
SLOZKA="letaky/${LETAK_ID}_${OBCHOD}_${DATUM_SLOZKA}"
mkdir -p "$SLOZKA"

# --- Uložení metadata.txt ---
cat > "$SLOZKA/metadata.txt" << EOF
Nazev:       $NAZEV
Obchod:      $OBCHOD
ID:          $LETAK_ID
Platnost od: $DATUM_OD
Platnost do: $DATUM_DO
Pocet stran: $CELKEM
Zdroj URL:   $LETAK_URL
Stazeno:     $(date '+%Y-%m-%d %H:%M:%S')
EOF
echo "Metadata: $SLOZKA/metadata.txt"

# --- Stahování obrázků ---
CDN_BASE="https://eu.leafletscdn.com/cz/data/${CDN_GROUP}/${LETAK_ID}"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -A "$UA" "${CDN_BASE}/0.jpg")

if [[ "$HTTP_CODE" == "200" ]]; then
    # Varianta A: přímý CDN přístup bez thumbor hashe
    echo "CDN přístup: přímý (HTTP 200)"
    EXT="jpg"
    for i in $(seq 0 $((CELKEM - 1))); do
        CISLO=$(printf '%02d' $((i + 1)))
        printf "  [%d/%d] strana %s... " "$((i + 1))" "$CELKEM" "$CISLO"
        if curl -sf -A "$UA" -o "$SLOZKA/strana_${CISLO}.${EXT}" "${CDN_BASE}/${i}.${EXT}"; then
            echo "OK"
        else
            echo "CHYBA"
        fi
        sleep 0.3
    done
else
    # Varianta B: scraping každé stránky (nutné pro thumbor hash)
    echo "CDN přístup: přes scraping (HTTP $HTTP_CODE na přímém CDN)"
    for page in $(seq 1 $CELKEM); do
        CISLO=$(printf '%02d' $page)
        printf "  [%d/%d] strana %s... " "$page" "$CELKEM" "$CISLO"

        curl -s -L -A "$UA" "${LETAK_URL}?page=${page}" -o "$TMP/page.html"

        IMG_URL=$(grep -oP 'https://eu\.leafletscdn\.com/thumbor/[^"]+' "$TMP/page.html" | head -1)

        if [[ -z "$IMG_URL" ]]; then
            echo "PŘESKOČENO (URL obrázku nenalezena)"
            continue
        fi

        EXT=$(echo "$IMG_URL" | grep -oP '\.\K(jpg|jpeg|png|webp)(?=\?|$)' | head -1)
        EXT=${EXT:-webp}

        if curl -sf -A "$UA" -o "$SLOZKA/strana_${CISLO}.${EXT}" "$IMG_URL"; then
            echo "OK"
        else
            echo "CHYBA"
        fi
        sleep 1
    done
fi

# --- Výsledek ---
STAZENO=$(ls "$SLOZKA"/strana_*.* 2>/dev/null | wc -l)
echo ""
echo "Hotovo: ${STAZENO}/${CELKEM} stran staženo"
echo "Výstup: ${SLOZKA}/"
