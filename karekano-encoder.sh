#!/usr/bin/env bash

# Organizar variáveis
entrada="video01.mkv"
legenda="legenda01.ass"
temp="temp01.ass"
saida="video01_softsub.mkv"

# Verificar dependências
for programa in ffmpeg sed; do
    if ! command -v "$programa" >/dev/null 2>&1; then
        echo "Erro: $programa não encontrado."
        exit 1
    fi
done

# Verificar arquivos de entrada
if [[ ! -f "$entrada" || ! -f "$legenda" ]]; then
    echo "Erro: verifique os arquivos de vídeo e legenda."
    exit 1
fi

# Aplicar alterações nos estilos da legenda
sed -E \
    -e 's/^(Style:[[:space:]]*EstiloA,)[^,]+,[^,]+/\1Arial,40/' \
    -e 's/^(Style:[[:space:]]*EstiloB,)[^,]+,[^,]+/\1Arial,35/' \
    "$legenda" > "$temp" || exit 1

# Adicionar a legenda ao vídeo
ffmpeg -i "$entrada" -i "$temp" \
    -map 0:v:0 -map 0:a:0 -map 1:s:0 \
    -c copy -disposition:s:0 default \
    "$saida"

# Remover arquivo temporário
rm -f "$temp"

echo "Processo concluído."
echo "Arquivo gerado: $saida"
