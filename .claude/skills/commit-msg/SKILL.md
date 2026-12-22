---
name: commit-msg
description: Proponuje komunikat commita w konwencji Conventional Commits na podstawie git diff --staged. Nie commituje.
disable-model-invocation: true
allowed-tools: Bash(git diff *)
---

## Zmiany przygotowane do commita

!`git diff --staged --stat`

!`git diff --staged -- . ':!uv.lock' ':!frontend/package-lock.json' | head -600`

## Instrukcje

1. Analizuj wyłącznie powyższy `git diff --staged`. Jeśli jest pusty, powiedz, że nie ma przygotowanych zmian
   (trzeba najpierw użyć `git add`), i zakończ.
2. Zaproponuj komunikat w konwencji Conventional Commits: `typ(zakres): opis`, gdzie typ to `feat`, `fix`,
   `docs`, `test`, `chore` albo `refactor`, a zakres jest opcjonalny (np. `frontend`).
3. Temat po angielsku (jak w historii repo), w trybie rozkazującym, bez kropki na końcu, do 72 znaków.
4. Treść dodaj tylko wtedy, gdy temat nie wystarcza: po pustej linii, krótko, co się zmieniło i dlaczego.
5. Bez `Co-Authored-By` i stopek o Claude.
6. Jeśli zmiany dotyczą niezwiązanych spraw, zaproponuj podział na kilka commitów z listą plików.
7. Pokaż komunikat w bloku kodu. Nie wykonuj commita: nie uruchamiaj `git add`, `git commit` ani `git push`.
