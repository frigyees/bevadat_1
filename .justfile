typst := "typst"
python := "python3"
out := "bevadat_1.pdf"

# The notes. Generated plots are kept in the tree, so this needs no Python.
default: pdf

pdf:
    {{typst}} compile --font-path fonts main.typ {{out}}

# Rebuild on every change.
watch:
    {{typst}} watch --font-path fonts main.typ {{out}}

# Regenerate plots in figures/generated/ (all, or only the named modules,
# e.g. `just figures t04_roc`). Needs figures/plots/requirements.txt.
figures *names:
    {{python}} figures/plots/build.py {{names}}

# All native diagrams on one sheet.
preview:
    {{typst}} compile --root . --font-path fonts figures/preview.typ

# Plots, then the notes.
all: figures pdf

clean:
    rm -f {{out}} figures/preview.pdf
    rm -rf figures/plots/__pycache__
