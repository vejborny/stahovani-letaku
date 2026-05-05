---
description: Najde nejlevnější nabídku požadovaného produktu napříč letáky v data.txt. Použití: /nejlevneji <název produktu>
allowed-tools:
  - Read
  - Glob
---

Tvým úkolem je najít nejlevnější nabídku produktu v aktuálních letácích.

Hledaný produkt: $ARGUMENTS

## Postup

### 1. Načti data

Přečti soubor `data.txt`. Pokud neexistuje nebo je prázdný, informuj uživatele že nejsou k dispozici žádná data a ukonči.

Formát řádků: `soubor;produkt;cena`
- `soubor` = relativní cesta k obrázku, např. `letaky/122782_lidl_04-05-2026/strana_01.jpg`
- `produkt` = název produktu
- `cena` = cena jako text, např. `39,90 Kč` nebo `49 Kč/kg`

### 2. Zjisti aktuálnost dat

Z pole `soubor` extrahuj datum platnosti letáku — je součástí názvu složky ve formátu `{ID}_{obchod}_{DD-MM-YYYY}`. Dnes je $CURRENT_DATE. Upozorni uživatele, pokud některé letáky jsou starší než 14 dní.

### 3. Filtruj relevantní záznamy

Pokud nebyly zadány žádné argumenty, vypiš nápovědu:
```
Použití: /nejlevneji <název produktu>
Příklad: /nejlevneji jahody
```

Vyhledej řádky, jejichž pole `produkt` obsahuje hledaný výraz (case-insensitive, ignoruj diakritiku). Zahrň i částečné shody — např. „jahody" najde „Jahody 500g", „Jahody čerstvé 1kg" apod.

Pokud nenajdeš žádnou shodu, informuj uživatele a ukonči.

### 4. Extrahuj obchod

Z pole `soubor` extrahuj název obchodu: název složky má formát `{ID}_{obchod}_{datum}` — obchod je druhý segment oddělený `_`. Příklad: z `letaky/122782_lidl_04-05-2026/strana_01.jpg` extrahuj `lidl`.

### 5. Porovnej ceny a seřaď

Převeď ceny na číselnou hodnotu pro porovnání (ignoruj měnu a jednotku — porovnávej jen číslo). Ceny jako `2+1 zdarma` nebo `akce` řaď na konec.

Seřaď výsledky od nejlevnější po nejdražší.

### 6. Výstup

Vypiš doporučení v tomto formátu — nejprve nejlepší nabídka zvýrazněně, pak tabulka všech nalezených:

```
Nejlevnější nabídka:
obchod;produkt;cena

Všechny nalezené nabídky:
obchod;produkt;cena
obchod;produkt;cena
...
```

Pokud existuje více nabídek se stejnou nejnižší cenou, vypiš je všechny jako doporučené.
