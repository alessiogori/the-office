# Reference automatica — the-office

Mappe generate da script a partire dalle sorgenti di verità. **Non modificarle a mano.**

| File | Sorgente | Generatore |
|---|---|---|
| [`catalogo-ruoli.md`](catalogo-ruoli.md) | `catalog/roles.json` (36 ruoli, 7 categorie) | [`genera-catalogo.py`](genera-catalogo.py) |

## Rigenerare

```bash
python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md
```

Da rilanciare dopo ogni modifica a `catalog/roles.json`. Ultima rigenerazione: 2026-12-08.

> Il progetto non è Laravel: gli script `build-*.php` di flow (function map, routes map, models map) non si applicano. L'unica mappa automatica utile è il catalogo dei ruoli.
