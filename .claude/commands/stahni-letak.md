---
description: Stáhne leták z letakomat.cz do složky letaky/. Použití: /stahni-letak <URL>
allowed-tools:
  - Bash(bash *)
  - Bash(wsl *)
---

Uživatel chce stáhnout leták z letakomat.cz.

Argumenty (URL letáku): $ARGUMENTS

Pokud nejsou zadány žádné argumenty, vypiš nápovědu:
```
Použití: /stahni-letak <URL letáku>
Příklad: /stahni-letak https://www.letakomat.cz/lidl/lidl-letak-spotrebni-zbozi-od-pondeli-04-05-2026-122782/
```

Jinak spusť bash skript a zobraz výstup. Zkus nejprve WSL, pak Git Bash:

```bash
# Zkus WSL
wsl bash stahni-letak.sh "$ARGUMENTS"
```

Pokud WSL selže (není dostupný), zkus:
```bash
bash stahni-letak.sh "$ARGUMENTS"
```

Po dokončení informuj uživatele o výsledku (počet stažených stran, výstupní složka).
