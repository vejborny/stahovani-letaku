# Projekt: Stahování letáků z letakomat.cz

## Co projekt dělá
Bash skript `stahni-letak.sh` stahuje stránky letáků z webu letakomat.cz.
Pro libovolnou URL letáku stáhne všechny stránky jako obrázky a uloží metadata.

## Výstupní struktura
```
letaky/
└── {ID}_{obchod}_{datum}/
    ├── metadata.txt       # název, obchod, ID, platnost, počet stran, zdroj URL
    ├── strana_01.jpg      # (nebo .webp podle dostupnosti)
    ├── strana_02.jpg
    └── ...
```

## Spuštění

### Přímo v terminálu
```bash
./stahni-letak.sh "https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/"
```

### Jako Claude skill (slash command)
```
/stahni-letak https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/
```
Skill je definován v `.claude/commands/stahni-letak.md` a spustí bash skript přes WSL nebo Git Bash.

### Extrakce produktů z obrázků (vision)
```
/extrahuj-produkty
/extrahuj-produkty lidl          # filtr — pouze letáky obsahující "lidl" v názvu složky
```
Skill je definován v `.claude/commands/extrahuj-produkty.md`. Projde obrázky v `letaky/`, pomocí Claude vision extrahuje produkty a ceny a připojí je do `data.txt`.

### Porovnání cen a doporučení
```
/nejlevneji jahody
/nejlevneji máslo 250g
```
Skill je definován v `.claude/commands/nejlevneji.md`. Prohledá `data.txt`, porovná ceny napříč obchody a doporučí nejlevnější nabídku ve formátu `obchod;produkt;cena`.

## Technické detaily
- Nástroje: `curl`, `grep -P` (PCRE), `sed`, `awk`, `mktemp`
- User-agent: Chrome/Windows (server vrací 403 bez UA)
- Obrázky jsou na CDN: `eu.leafletscdn.com` přes Thumbor proxy
- **Varianta A** (preferovaná): přímý CDN přístup `…/cz/data/{group}/{ID}/{page}.jpg`
- **Varianta B** (fallback): scraping každé stránky `?page=N` kvůli Thumbor HMAC hashi
- Mezi požadavky je `sleep` (0.3 s pro var. A, 1 s pro var. B)

## Výstupní soubor data.txt

`data.txt` v kořenovém adresáři — CSV s oddělovačem `;`, bez hlavičky:
```
letaky/122782_lidl_04-05-2026/strana_01.jpg;Jahody 500g;39,90 Kč
letaky/122782_lidl_04-05-2026/strana_01.jpg;Mléko plnotučné 1l;25,90 Kč
letaky/122782_lidl_04-05-2026/strana_02.jpg;Máslo 250g;49 Kč
```
Formát sloupců: `soubor;produkt;cena`

## Omezení
- Vyžaduje bash s PCRE podporou (WSL nebo Git Bash s grep -P)
- Funguje pouze pro letakomat.cz (parsování HTML je specifické pro tento web)
- Pokud web změní strukturu HTML, může selhat extrakce metadat nebo URL obrázků
