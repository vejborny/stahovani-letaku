---
description: Projde obrázky letáků ve složce letaky/, extrahuje produkty a ceny, výsledky připojí do data.txt.
allowed-tools:
  - Glob
  - Read
  - Bash(cat *)
  - Bash(echo *)
  - Bash(mkdir *)
  - Write
---

Tvým úkolem je projít obrázky letáků ve složce `letaky/`, z každého obrázku extrahovat produkty a ceny a výsledky připojit (append) do souboru `data.txt` v kořenovém adresáři projektu.

Argumenty (volitelně název podsložky nebo filtr): $ARGUMENTS

## Postup

### 1. Najdi obrázky

Pomocí Glob najdi všechny obrázky: `letaky/**/*.jpg`, `letaky/**/*.jpeg`, `letaky/**/*.png`, `letaky/**/*.webp`

Pokud byly zadány argumenty, filtruj pouze složky/soubory obsahující daný řetězec.

Obrázky seřaď podle složky (leták) a pak podle čísla strany.

### 2. Pro každou složku letáku

Přečti `metadata.txt` v dané složce (pokud existuje) — z něj získáš: Nazev, Obchod, Platnost od, Platnost do.

### 3. Pro každý obrázek

Přečti obrázek nástrojem Read (podporuje JPG/PNG/WebP). Analyzuj jeho obsah a extrahuj všechny viditelné:
- názvy produktů
- ceny (číslo + měna/jednotka, např. "29,90 Kč", "49 Kč/kg", "2+1 zdarma")
- případně gramáž/množství pokud je uvedeno u ceny

Buď důkladný — procházej celý obrázek, zachyť i akce, slevy, křížkové ceny.

### 4. Formát záznamu v data.txt

Každý nalezený produkt zapisuj jako jeden řádek ve formátu CSV s oddělovačem `;`:
```
soubor;produkt;cena
```

Kde:
- `soubor` = relativní cesta k obrázku, např. `letaky/122782_lidl_04-05-2026/strana_01.jpg`
- `produkt` = název produktu (případně včetně gramáže/množství), např. `Jahody 500g`
- `cena` = cena přesně jak je uvedena na letáku, např. `39,90 Kč` nebo `49 Kč/kg`

Pokud má produkt křížkovou (původní) cenu i akční cenu, zapiš akční cenu.

Pokud na obrázku nejsou žádné produkty s cenou, nezapisuj žádný řádek.

Nezapisuj hlavičkový řádek (`soubor;produkt;cena`) — pouze datové řádky.

### 5. Zápis do data.txt

Celý výstup pro zpracovaný leták připoj (append) na konec souboru `data.txt` v aktuálním adresáři. Soubor vytvoř pokud neexistuje.

Ke čtení existujícího obsahu data.txt použij Read, k zápisu Write (s celým původním obsahem + nový obsah připojen na konec).

### 6. Závěrečné shrnutí

Vypiš uživateli:
- Kolik letáků bylo zpracováno
- Kolik stran celkem
- Kolik produktů bylo nalezeno
- Cesta k výstupnímu souboru
