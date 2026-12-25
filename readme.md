# Bevezetés az adattudományba 1

Vizsgajegyzet Pintér József és Molontay Roland tananyagai alapján a *Bevezetés az adattudományba 1* kurzushoz.

## Fordítás

```bash
just all
just pdf      # a PDF fordítása
just watch    # folyamatos újrafordítás
just figures  # az ábrák kiírása
just preview  # az ábrák gyors megtekintése
```

## Elrendezés

- `main.typ`: gyűjtődokumentum
- `macros.typ`: szövegkörnyezetek, ábrák
- `lib/`: sablon
- `sections/tNN.typ`: az NN-edik tétel anyaga
- `figures/`: Typst és Python fájlok az ábrák létrehozásához
- `fonts/`: a szükséges betűtípusok
- `.justfile`: a fenti parancsok receptjei
