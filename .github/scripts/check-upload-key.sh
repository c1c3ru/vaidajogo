#!/usr/bin/env bash
# Compara o certificado que assina o AAB com a chave de upload que a Play espera.
# Roda antes de abrir uma edição, para que uma chave divergente falhe sem chamar a Play.
set -euo pipefail
bundle="${1:?Informe o caminho do AAB}"
registry=docs/play-store/upload-certificate.sha1
[[ -s "$registry" ]] || { echo "::error::Arquivo $registry ausente ou vazio."; exit 1; }
expected=$(grep -v '^[[:space:]]*#' "$registry" | tr -d '[:space:]' | tr 'a-f' 'A-F')
[[ "$expected" =~ ^([0-9A-F]{2}:){19}[0-9A-F]{2}$ ]] || {
  echo "::error::$registry deve conter um SHA-1 no formato AA:BB:...:TT."
  exit 1
}
found=$(keytool -printcert -jarfile "$bundle" -rfc | openssl x509 -noout -fingerprint -sha1 | cut -d= -f2 | tr 'a-f' 'A-F')
if [[ "$found" != "$expected" ]]; then
  echo "::error title=Chave de upload divergente::O AAB está assinado com SHA-1 $found, mas a Play espera $expected. Nada foi enviado. Veja docs/play-store/GOOGLE-PLAY-OIDC.md, seção Chave de upload."
  exit 1
fi
echo "Chave de upload confere com a registrada na Play ($found)."
