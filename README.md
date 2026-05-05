# Stahování letáků z letakomat.cz

Bash skript a sada Claude Code skills pro stahování letáků, extrakci produktů a porovnání cen.

## Požadavky

- bash s PCRE podporou — **WSL** nebo **Git Bash**
- `curl`, `grep -P`, `sed`, `awk`, `mktemp`

## Použití

### 1. Stažení letáku

```bash
# Přímo v terminálu (WSL / Git Bash)
./stahni-letak.sh "https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/"

# Nebo jako Claude skill
/stahni-letak https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/
```

Výstup se uloží do `letaky/{ID}_{obchod}_{datum}/`:

```
letaky/
└── 122782_lidl_04-05-2026/
    ├── metadata.txt
    ├── strana_01.jpg
    ├── strana_02.jpg
    └── ...
```

### 2. Extrakce produktů a cen

```bash
/extrahuj-produkty               # všechny letáky
/extrahuj-produkty lidl          # pouze letáky s "lidl" v názvu složky
```

Výsledky se připojí do `data.txt` (formát `soubor;produkt;cena`):

```
letaky/122782_lidl_04-05-2026/strana_01.jpg;Jahody 500g;39,90 Kč
letaky/122782_lidl_04-05-2026/strana_02.jpg;Máslo 250g;49 Kč
```

### 3. Porovnání cen

```bash
/nejlevneji jahody
/nejlevneji máslo 250g
```

Prohledá `data.txt` a doporučí nejlevnější nabídku napříč všemi obchody.

## Technické poznámky

- Skript posílá User-Agent Chrome/Windows — bez něj server vrací 403.
- **Varianta A** (preferovaná): přímý CDN přístup `eu.leafletscdn.com/cz/data/{group}/{ID}/{page}.jpg`
- **Varianta B** (fallback): scraping každé podstránky `?page=N` pro získání Thumbor HMAC URL
- Skript funguje pouze pro `letakomat.cz`; při změně struktury HTML může selhat extrakce metadat.
