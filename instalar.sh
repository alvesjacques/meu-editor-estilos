#!/usr/bin/env bash
# Meu Editor: abre um estilo de vídeo nesta conversa do Claude Code. Uso: instalar.sh ESTILO CODIGO
# Só cria a pasta meu-editor, dentro do projeto. Não pede senha, não lê chaves e não envia nada
set -u
E="${1:-}"; C="$(printf '%s' "${2:-}" | tr 'a-z' 'A-Z' | tr -cd 'A-Z0-9')"; DE="https://raw.githubusercontent.com/alvesjacques/meu-editor-estilos/main"
case "${MEU_EDITOR_TESTE:-}" in http://127.0.0.1:*) DE="$MEU_EDITOR_TESTE";; esac
erro() { echo "ERRO: $1"; exit 1; }
[[ "$E" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] && [ "${#C}" = 20 ] || erro "o texto veio incompleto. Peça para a pessoa tocar em Copiar de novo na página e colar aqui."
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
N="$(curl -sS --max-time 90 -o "$T/e" -w '%{http_code}' "$DE/estilos/$E.bin" 2>/dev/null)" || N=000
[ "$N" = 404 ] && erro "este estilo tem uma versão mais nova. Peça para a pessoa tocar em Copiar de novo na página e colar aqui."
[ "$N" = 200 ] || erro "não consegui baixar o estilo (resposta $N). A rede deste ambiente pode estar desligada: no menu ⋯ da conversa, Edit environment, deixe Network access no padrão."
printf '%s' "$C" | openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -in "$T/e" -out "$T/e.zip" -pass stdin 2>/dev/null || erro "o código não abriu o estilo. Peça para a pessoa tocar em Copiar de novo na página e colar aqui."
mkdir "$T/x"; { unzip -q "$T/e.zip" -d "$T/x" 2>/dev/null || python3 -m zipfile -e "$T/e.zip" "$T/x" 2>/dev/null; } || erro "o código não abriu o estilo. Peça para a pessoa tocar em Copiar de novo na página e colar aqui."
S="$(cd "$T/x" && ls -d reels-* 2>/dev/null | head -1)"; [ -n "$S" ] && [ -f "$T/x/$S/SKILL.md" ] && [ -f "$T/x/baixar-estilo/SKILL.md" ] && [ -z "$(find "$T/x" -type l)" ] || erro "arquivo do estilo inválido"
P="$(git rev-parse --show-toplevel 2>/dev/null || pwd)/meu-editor"; mkdir -p "$P"
# o que a pessoa mudou no estilo dela fica como está; as instruções de apoio são sempre as mais novas
[ -e "$P/$S" ] || cp -R "$T/x/$S" "$P/$S"; for A in baixar-estilo minhas-paginas criar-meu-estilo; do [ -d "$T/x/$A" ] && { rm -rf "${P:?}/$A"; cp -R "$T/x/$A" "$P/$A"; }; done
echo "PRONTO $P/$S"
echo "AGORA: leia $P/baixar-estilo/SKILL.md e siga a partir do passo 4, usando o estilo instalado em $P/$S."
echo "Nos SKILL.md, \${CLAUDE_SKILL_DIR} é a pasta da própria skill, dentro de $P."
