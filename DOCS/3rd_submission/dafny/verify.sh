#!/usr/bin/env bash
# Verifica todos os ficheiros Dafny desta pasta. Falha se algum não verificar.
# Uso (a partir de qualquer pasta):  ./verify.sh
set -euo pipefail
cd "$(dirname "$0")"
dafny --version
status=0
for f in *.dfy; do
  echo "== $f"
  # proíbe atalhos que tornam a prova vazia
  if grep -nE '^[^/]*(\bassume\b|\{:axiom\}|\{:verify false\})' "$f"; then
    echo "   ERRO: $f usa assume / {:axiom} / {:verify false}"; status=1
  fi
  dafny verify "$f" || status=1
done
exit $status
