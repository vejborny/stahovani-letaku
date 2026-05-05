# PLAN: stahnout_letak.sh



## Cíl

Bash skript pro staení všech stránek letáku z 
letakomat.cz jako WebP obrázkù.



## Vstup

```bash

./stahnout_letak.sh 
<URL_letaku>

```

Pøíklad:

```bash

./stahnout_letak.sh 
https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/

```



## Vıstup

Sloka `letaky/` s obrázky pojmenovanımi:

```

letaky/

  lidl-1-20260505.webp

  lidl-2-20260505.webp

  ...

  lidl-28-20260505.webp

```

Formát názvu: `{supermarket}-{strana}-{YYYYMMDD}.webp`



## Kroky implementace



### 1. Parsování metadat z URL

- 
**Supermarket**: první segment cesty za doménou

  ```bash

  SUPERMARKET=$(echo
"$URL"
| grep
-oP 
'letakomat\.cz/\K[^/]+')

  # › "lidl"

  ```

- 
**Timestamp**: datum spuštìní skriptu

  ```bash

  TIMESTAMP=$(date
+%Y%m%d)

  # › "20260505"

  ```

- 
**Base URL**: vstupní URL normalizovaná (bez trailing slash)

  ```bash

  BASE_URL=$(echo
"$URL"
| sed
's|/$||')

  ```



### 2. Staení hlavní stránky a zjištìní poètu stran

```bash

HTML=$(curl
-sL 
"$BASE_URL")

TOTAL_PAGES=$(echo
"$HTML"
| grep
-oP 
'page=\K\d+' | 
sort -n 
| tail 
-1)

```

Fallback: pokud stránka neobsahuje `?page=`, jde o leták s 1 stranou ›
`TOTAL_PAGES=1`.



### 3. Smyèka pøes všechny stránky

Pro kadou stránku `N` od 1 do 
`TOTAL_PAGES`:



1. Sestavit URL stránky:

   - Stránka 1 › 
`$BASE_URL` (bez parametru)

   - Stránka N > 1 › 
`${BASE_URL}/?page=${N}`



2. Stáhnout HTML stránky:

   ```bash

   PAGE_HTML=$(curl
-sL 
"$PAGE_URL")

   ```



3. Extrahovat URL obrázku z CDN (Thumbor):

   ```bash

   IMG_URL=$(echo
"$PAGE_HTML"
| grep
-oP 
'https://eu\.leafletscdn\.com/thumbor/[^"'\'']+'
| head
-1)

   ```



4. Stáhnout obrázek a uloit:

   ```bash

   curl -sL "$IMG_URL" -o
"letaky/${SUPERMARKET}-${N}-${TIMESTAMP}.webp"

   ```



### 4. Vıstupní sloka

Sloka `letaky/` musí existovat pøed spuštìním smyèky:

```bash

mkdir 
-p letaky

```



## Závislosti

Pouze standardní nástroje (nevyadují instalaci na bìném Linuxu/WSL):

- 
`curl` — stahování HTML i obrázkù

- 
`grep` s `-oP` (Perl regex) — extrakce URL

- 
`sed` — normalizace URL

- 
`date`, `mkdir`, 
`seq` — základní shell utility



## Rizika a okrajové pøípady

| Pøípad | Øešení |

|---|---|

| CDN URL nenalezena na stránce | Vypsat varování a pøeskoèit stránku |

| Stránka 1 nemá `?page=1` parametr | Pouít
`$BASE_URL` bez parametru |

| Skript spuštìn bez argumentu | Vypsat usage a ukonèit s exit 1 |

| Sloka `letaky/` neexistuje | 
`mkdir -p` ji vytvoøí automaticky |



## Claude Code Skill



### Soubor

`.claude/commands/stahnout-letak.md`



### Obsah skriptu

```markdown

Spus bash skript `stahnout_letak.sh` s URL letáku jako argumentem a stáhni všechny stránky do sloky
`letaky/`.



URL letáku: $ARGUMENTS



Kroky:

1. Ovìø, e soubor 
`stahnout_letak.sh` existuje v aktuálním adresáøi

2. Pokud ne, vypiš chybu a skonèi

3. Spus: 
`bash stahnout_letak.sh <URL>`

4. Vypiš vısledek — kolik obrázkù bylo staeno a do jaké sloky

```



### Pouití

```

/stahnout-letak 
https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/

```



## Claude Code Skill: extrahuj-produkty



### Soubor

`.claude/commands/extrahuj-produkty.md`



### Obsah skill souboru

```markdown

Projdi všechny obrázky ve sloce `letaky/` a pro kadı extrahuj produkty a ceny.

Vısledky zapište (append) do souboru `data.txt` v koøenovém adresáøi.



Kroky:

1. Vylistuj všechny soubory 
`*.webp` ve sloce `letaky/` (seøazené abecednì)

2. Pro kadı soubor:

   a. Naèti obrázek pomocí Read toolu

   b. Extrahuj všechny produkty a jejich ceny viditelné na obrázku

   c. Pro kadı produkt zapiš jeden øádek do 
`data.txt` ve formátu:

      soubor;produkt;cena

3. Pouij append (nepøepisuj existující obsah
`data.txt`)

4. Po dokonèení vypiš poèet zpracovanıch obrázkù a poèet zapsanıch øádkù

```



### Formát vıstupu (`data.txt`)

```

lidl-1-20260505.webp;Rajèata cherry 500g;39,90 Kè

lidl-1-20260505.webp;Jogurt Choceòskı 150g;12,90 Kè

lidl-2-20260505.webp;Kuøecí prsa 1kg;89,90 Kè

```



### Pouití

```

/extrahuj-produkty

```



### Poznámky

- Skill vyuívá Claude vision (Read tool na
`.webp` soubory) — bash nestaèí pro analızu obsahu obrázku

- Ceny zapisovat pøesnì tak, jak jsou na obrázku (vèetnì jednotky Kè / € / %)

- Pokud cena na obrázku chybí nebo není èitelná, zapsat prázdnı øetìzec za druhı støedník



## Claude Code Skill: najdi-nejlevneji



### Soubor

`.claude/commands/najdi-nejlevneji.md`



### Obsah skill souboru

```markdown

Naèti soubor `data.txt` a doporuè uivateli, kde nejlevnìji koupí poadovanı produkt.



Hledanı produkt: $ARGUMENTS



Kroky:

1. Naèti celı soubor 
`data.txt` (formát øádkù: soubor;produkt;cena)

2. Vyfiltruj øádky, kde název produktu obsahuje hledanı vıraz (case-insensitive, èásteèná shoda)

3. Z názvu souboru extrahuj název obchodu (první segment pøed pomlèkou, napø.
`lidl-1-20260505.webp` › 
`lidl`)

4. Porovnej ceny nalezenıch produktù napøíè obchody

5. Seøaï vısledky od nejlevnìjšího po nejdraší

6. Vypiš doporuèení v tomto formátu — jeden øádek na obchod:

   Obchod;produkt;cena

7. Pokud ádnı produkt neodpovídá hledání, vypiš: "Produkt nenalezen v data.txt"

```



### Pøíklad vıstupu

```

Hledám: "jogurt"



lidl;Jogurt Choceòskı 150g;10,90 Kè

albert;Jogurt Hollandia 200g;12,90 Kè

billa;Jogurt Danone 125g;15,90 Kè



Doporuèuji: lidl — Jogurt Choceòskı 150g za 10,90 Kè

```



### Pouití

```

/najdi-nejlevneji jogurt

/najdi-nejlevneji kuøecí prsa

```



### Poznámky

- Ceny porovnávat numericky (èeské desetinné èárky:
`39,90` › 
`39.90`)

- Pokud jsou rùzné gramáe, upozornit uivatele a vypsat všechny varianty

- Obchod = první segment názvu souboru pøed první pomlèkou



## Stav

- [x] Implementace
`stahnout_letak.sh`

- [x] Implementace skill
`.claude/commands/stahnout-letak.md`

- [x] Implementace skill
`.claude/commands/extrahuj-produkty.md`

- [x] Implementace skill
`.claude/commands/najdi-nejlevneji.md`

- [x] Testování na lidl-letak-122782 (28 stran) — 28/28 OK

- [x] Uzavøeno

