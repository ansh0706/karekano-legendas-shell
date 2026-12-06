# Karekano legendas shell

<img alt="Bash" src="https://img.shields.io/badge/Shell_Script-Bash-4EAA25?style=plastic&logo=gnubash&logoColor=white">

Neste guia você aprenderá a trabalhar com arquivos de vídeo e legendas.
O conteúdo ensina a identificar e extrair faixas, adicionar legendas, editar metadados e realizar ajustes em vídeo/áudio. 

No final da seção, são apresentados exemplos com `sed` e Shell Script para automatizar essas tarefas.

<p align="center">
  <img src="assets/kare_kano.png" width="700">
</p>

## Descrição:

###### Os programas apresentados neste repositório são apenas testes de edição de legendas no formato .ass, desenvolvidos em Bash com FFmpeg para o KareKano HD Project.
###### Alguns desses scripts também funcionam como utilitários do dia a dia e podem ser adaptados para codificar (*encode*) outros formatos de vídeo, como filmes e séries.
###### Os programas aqui reunidos foram desenvolvidos pensando na plataforma **Linux** e sistemas **UNIX** em geral. Por isso, podem não funcionar em ambientes **Windows.**

## Inspecionar mídia

Antes de modificar um vídeo, é importante conhecer sua estrutura.

O `ffprobe`, ferramenta que acompanha o FFmpeg, permite consultar essas informações sem alterar o arquivo.

### Consultar faixas

```
ffprobe -i 'video01.mkv'
```

O comando exibe informações sobre o arquivo, como:

- Codecs utilizados.
- Resolução do vídeo.
- Duração.
- Faixas de áudio e legenda.

O parâmetro `-i` indica o arquivo que será analisado.

<p align="center">
  <img src="assets/comando_ffprobe.png" width="700">
</p>

**Dica:** antes de extrair uma faixa, confira a saída do `ffprobe`. Isso ajuda a identificar qual legenda ou áudio você pretende utilizar.

## Extrair legendas

Encontrou a faixa que procurava? Vamos extraí-la!

O FFmpeg permite copiar uma legenda armazenada em um arquivo `.mkv`. Para isso, a opção `-map` seleciona a faixa e `-c:s copy` copia o conteúdo sem recodificação.

### Extrair uma faixa

```
ffmpeg -i 'video01.mkv' -map 0:s:0 -c:s copy legenda01.ass
```

O identificador `0:s:0` seleciona a primeira faixa de legenda do primeiro arquivo de entrada. 

| Identificador | Significado                  |
| ------------- | ---------------------------- |
| `0`           | Primeiro arquivo de entrada. |
| `s`           | Legenda (*subtitle*).        |
| `0`           | Primeira faixa de legenda.   |

### Extração em lote

Tem vários episódios na mesma pasta? 

Em vez de executar o comando um por um, podemos usar um laço `for` para processar todos os arquivos `.mkv`.

```
for f in *.mkv; do
    ffmpeg -i "$f" -map 0:s:0 -c:s copy "${f%.mkv}.ass"
done
```

Veja a função dos elementos:

- `*.mkv`: seleciona os arquivos com essa extensão.
- `"$f"`: representa o arquivo processado.
- `${f%.mkv}.ass`: substitui `.mkv` por `.ass` no nome de saída.

As aspas preservam nomes que contenham espaços ou caracteres especiais. Um pequeno detalhe que evita bastante dor de cabeça!

## Metadados das faixas

Metadados são informações que ajudam a identificar um arquivo e suas faixas, como título, idioma e nome. O FFmpeg utiliza o parâmetro `-metadata` para definir esses dados.

### Definir metadados

```
ffmpeg -i 'video01.mkv' -map 0 -c copy \
-metadata title="Video 01" \
-metadata:s:a:0 title="Audio Japones" \
-metadata:s:s:0 title="Portugues" \
video01_pronto.mkv
```

Vamos entender eles:

- `-map 0`: seleciona todos os fluxos do arquivo original.
- `-metadata title`: define o título do arquivo.
- `-metadata:s:a:0 title`: define o nome da primeira faixa de áudio.
- `-metadata:s:s:0 title`: define o nome da primeira faixa de legenda.

A identificação `a` representa áudio (*audio*) e `s` representa legenda (*subtitle*).

### Faixa padrão

O parâmetro `-disposition` permite indicar qual faixa será considerada padrão pelo player.

```
ffmpeg -i 'video01.mkv' -map 0 -c copy \
-metadata title="Video 01" \
-metadata:s:a:0 title="Audio Japones" \
-metadata:s:s:0 title="Portugues" \
-disposition:s:0 default \
video01_pronto.mkv
```

A opção `-disposition:s:0 default` marca a primeira faixa de legenda como padrão.

A seleção automática depende do suporte e das configurações de cada player.

## Softsub e Hardsub

Chegamos a uma escolha importante, como a legenda será inserida no vídeo? 

Existem duas possibilidades principais: mantê-la como uma faixa independente ou incorporá-las à imagem.

### Softsub: legenda selecionável

No formato *softsub*, a legenda permanece separada da imagem e é armazenada como uma faixa dentro do contêiner.

A vantagem é poder ativar ou desativar a legenda durante a reprodução, conforme a preferência de quem está assistindo.

```bash
ffmpeg -i 'video01.mkv' -i legenda01.ass \
-map 0:v:0 -map 0:a:0 -map 1:s:0 \
-c copy -disposition:s:0 default \
video01_softsub.mkv
```

O comando utiliza dois arquivos de entrada:

- `0:v:0`: vídeo do primeiro arquivo.
- `0:a:0`: primeira faixa de áudio do primeiro arquivo.
- `1:s:0`: primeira faixa de legenda do segundo arquivo.

A opção `-c copy` evita a recodificação das faixas. 

### Hardsub: legenda incorporada à imagem

No *hardsub*, a legenda é desenhada aos quadros do vídeo durante a codificação.

Diferente do softsub, não é possível desativá-la pelo player. O texto passa a fazer parte da própria imagem.

```bash
ffmpeg -i 'video01.mkv' \
-vf "subtitles=legenda01.ass" \
-c:v libx264 -crf 20 -preset medium \
-c:a aac -b:a 192k \
video01_hardsub.mp4
```

O filtro `subtitles` aplica a legenda à imagem. O vídeo deve passar por uma nova codificação, que determina os codecs e a qualidade do vídeo e do áudio.

### Codecs

O codec determina como o vídeo será comprimido e armazenado.

| Codec | Característica |
|---|---|
| `libx264` | H.264, compatível com a maioria dos dispositivos e players. |
| `libx265` | H.265/HEVC, oferece melhor compressão, mas demanda mais recursos do sistema. |

### Qualidade com Crf

O parâmetro `-crf` controla o nível de qualidade da codificação. Quanto menor o valor, maior a qualidade e, geralmente, o tamanho do arquivo.

| Crf | Resultado aproximado |
|---|---|
| 18 | Alta qualidade. |
| 20–23 | Equilíbrio entre qualidade e tamanho. |
| 25–28 | Maior compressão e perda de qualidade. |

Os valores são referências comuns para H.264. O resultado pode variar conforme o codec e o conteúdo do vídeo.

### Preset

O `-preset` define a velocidade de codificação e o tamanho final do arquivo.

As opções incluem:

`ultrafast`, `superfast`, `veryfast`, `faster`, `fast`, `medium`, `slow`, `slower` e `veryslow`.

Presets mais lentos levam mais tempo para processar o vídeo, mas podem gerar arquivos menores com o mesmo valor de Crf.

### Áudio

Os parâmetros `-c:a` e `-b:a` definem o codec e a taxa de bits do áudio.

```bash
-c:a aac -b:a 192k
```

- `-c:a aac`: seleciona o codec AAC.
- `-b:a 192k`: estabelece a taxa de bits em 192 kbps.

Outras taxas comuns são `128k`, `160k` e `192k`. A escolha depende da qualidade escolhida e do espaço de armazenamento.

## Editar vídeo e áudio

O FFmpeg também permite selecionar intervalos de um vídeo, extrair áudio e ajustar a sincronia entre imagem e som.

### Cortar vídeo

```bash
ffmpeg -ss 00:01:00 -i 'video01.mkv' -to 00:02:00 -c copy corte01.mkv
```

- `-ss 00:01:00`: define o ponto inicial do corte.
- `-to 00:02:00`: define o ponto final.
- `-c copy`: copia as faixas sem recodificação.

O uso de `-ss` antes de `-i` permite realizar uma busca mais rápida, embora a precisão do corte dependa dos pontos de referência do vídeo.

### Extrair áudio

Para salvar apenas o som de um vídeo em `mp3`, utilize:

```bash
ffmpeg -i 'video01.mkv' -vn -q:a 2 audio01.mp3
```

- `-vn`: descarta o fluxo de vídeo.
- `-q:a 2`: define a qualidade variável do `mp3`. Valores menores representam maior qualidade.

### Sincronizar áudio

Pequenos atrasos entre imagem e som podem ser corrigidos com o filtro `adelay`.

```bash
ffmpeg -i 'video01.mkv' -c:v copy -af "adelay=50|50" video01_sinc.mkv
```

A opção `-c:v copy` preserva o vídeo original. O filtro `adelay` adiciona 50 milissegundos de atraso aos canais de áudio.

O valor pode ser ajustado conforme a diferença identificada.

## Editar legendas com sed

O `sed` (*Stream Editor*) é uma ferramenta de edição de texto pelo terminal. Ele permite localizar e substituir trechos de texto por meio de comandos.

Nos arquivos `.ass`, ele é bastante útil para modificar estilos, fontes e tamanhos de uma só vez.

### Salvar a saída em arquivo

Por padrão, o `sed` apresenta o resultado no terminal. O operador `>` permite direcionar esse conteúdo para outro arquivo.

```bash
sed 's/antigo/novo/' legenda01.ass > temp01.ass
```

O `s/antigo/novo/` substitui a ocorrência de `antigo` por `novo`, e o `> temp01.ass` grava o resultado.

**Atenção:** não use o mesmo arquivo como entrada e destino do `sed`. Isso pode apagar o conteúdo original antes da leitura.

### Editar diálogos (opcional)

Embora seja pouco prático editar diálogos dessa maneira, em algumas situações pode ser necessário corrigir uma fala ou substituir um trecho de texto pelo terminal. O `sed` permite realizar essas alterações no arquivo `.ass` sem abrir o editor de legendas.

**Trecho extraído:**

```
Dialogue: 0,0:00:00.10,0:00:06.73,TV,,0,0,0,,Ao assistir anime, ilumine seu\Nquarto e não se sente tão perto da tela.
```

O comando abaixo substitui o trecho `não se sente tão perto` por `mantenha distância`:

```
sed '/^Dialogue:/ s/não se sente tão perto/mantenha distância/' KareKano01.ass > temp01.ass
```

**Resultado:**

```
Dialogue: 0,0:00:00.10,0:00:06.73,TV,,0,0,0,,Ao assistir anime, ilumine seu\Nquarto e mantenha distância da tela.
```

A expressão `/^Dialogue:/` restringe a substituição às linhas de diálogo. O resultado é gravado em `temp01.ass`, sem mudar o arquivo original.

### Estilos da legenda

O projeto utiliza estilos específicos para organizar a aparência das legendas. Antes de fazer alterações com `sed`, vale conhecer esses nomes.

**Estilos principais:**

- `Yume`
- `Textos`
- `Kareshi`
- `Act`
- `Tenshi`
- `Opening`
- `Ending`
- `Creditos`
- `Kanojo`
- `Kanojo2`
- `Kanojo3`
- `Dream`
- `OpKanji`

**Estilos de furigana:**

- `(Fansub)-furigana`
- `(Tsutzuku)-furigana`
- `(Opening)-furigana`
- `(TV)-furigana`
- `(Tenshi)-furigana`
- `(EdKanji)-furigana`
- `(Ending)-furigana`
- `(Yume)-furigana`

Alguns estilos atendem a funções específicas. `(Ending)-furigana`, por exemplo, é utilizado no karaokê do romaji exibido sobre o *Ending*. O estilo `OpKanji` define a fonte dos caracteres posicionados à direita da *Opening*, presentes nas duas aberturas.

Os estilos possuem configurações próprias de fonte, tamanho e posicionamento. Alterações nesses parâmetros podem causar conflitos na exibição. Se os estilos não forem carregados, o sistema aplica a fonte Arial como padrão, o que pode comprometer o posicionamento dos elementos.

Para testar o resultado de cada um desses estilos, você deve ter o pacote de [fontes](https://github.com/ansh0706/karekano-legendas-shell/tree/main/Fontes), presente neste repositório, instalado localmente na sua máquina.

### Expressões regulares

Até aqui, utilizamos comandos de substituição mais simples. Mas o sed oferece outro recurso bastante útil: as expressões regulares estendidas (*Extended Regular Expressions*).

Esses padrões facilitam a identificação de elementos no texto, como nomes de estilos e campos separados por vírgulas.

Alguns elementos importantes:

| Expressão      | Significado                                  |
| -------------- | -------------------------------------------- |
| `^`            | Início da linha.                             |
| `[[:space:]]*` | Zero ou mais espaços ou tabulações.          |
| `[^,]+`        | Um ou mais caracteres diferentes de vírgula. |
| `[0-9]+`       | Uma ou mais ocorrências de números.          |
| `(...)`        | Grupo de captura.                            |
| `\1`, `\2`     | Referências aos grupos capturados.           |

### Grupos de captura

Os grupos de captura permitem preservar partes de uma linha durante uma substituição.

Na seção `V4+ Styles` de um arquivo `.ass`, a linha `Format:` define a ordem dos campos. 

As linhas `Style:` apresentam os valores correspondentes:

```
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Kanojo,DomBold BT,54,&H00FFFFFF,&H00FFFFFF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,2,23,23,23,0
```

O comando abaixo altera a fonte e o tamanho do estilo `Kanojo`, sem mudar os demais elementos.

```
sed -E 's/^(Style:[[:space:]]*Kanojo,)[^,]+,[^,]+/\1Arial,40/' legenda01.ass
```

Vamos separar a expressão para entender o que acontece:

- `(Style:[[:space:]]*Kanojo,)`: captura o início da linha e o nome do estilo.
- `[^,]+,[^,]+`: identifica os campos de fonte e tamanho.
- `\1Arial,40`: mantém o grupo capturado e substitui a fonte por `Arial` e o tamanho por `40`.

A ordem dos campos é definida pela linha `Format:` da seção `[V4+ Styles]`. Confira esse formato antes de aplicar substituições.

### Múltiplas regras

A opção `-e` permite aplicar várias regras de substituição na mesma execução do `sed`.

```
sed -E \
-e 's/^(Style:[[:space:]]*Kanojo,)[^,]+,[^,]+/\1Arial,40/' \
-e 's/^(Style:[[:space:]]*Act,)[^,]+,[^,]+/\1Arial,35/' \
legenda01.ass > temp01.ass
```

As regras alteram a fonte e o tamanho dos estilos `Kanojo` e `Act`, respectivamente.

### FFmpeg e sed

Após modificar a legenda, ela pode ser adicionada ao vídeo com o FFmpeg.

```
sed -E \
-e 's/^(Style:[[:space:]]*Kanojo,)[^,]+,[^,]+/\1Arial,40/' \
-e 's/^(Style:[[:space:]]*Act,)[^,]+,[^,]+/\1Arial,35/' \
legenda01.ass > temp01.ass && \
ffmpeg -i 'video01.mkv' -i temp01.ass \
-map 0:v:0 -map 0:a:0 -map 1:s:0 \
-c copy -disposition:s:0 default \
video01_softsub.mkv && \
rm temp01.ass
```

O operador `&&` encadeia as operações. Os comandos só são executados quando o anterior termina sem erros.

Esse fluxo:

1. O `sed` modifica os estilos da legenda.
2. O FFmpeg adiciona a legenda ao vídeo.
3. O `rm` remove o arquivo temporário após a conclusão bem-sucedida.

## Shell Script

Quando uma operação envolve vários comandos, eles podem ser reunidos em um arquivo `.sh` e executados em conjunto.

O Shell Script utiliza um interpretador, como o Bash, para executar essas instruções em sequência. Isso facilita a reutilização de comandos e evita repetições.

A primeira linha do script é chamada de *shebang*. Ela indica qual interpretador será utilizado.

```bash
#!/usr/bin/env bash
```

### Permissões

Depois de salvar o arquivo, conceda permissão de execução:

```bash
chmod +x karekano-encoder.sh
```

Execute o script pelo terminal:

```bash
./karekano-encoder.sh
```

### Variáveis

Uma boa prática é concentrar os nomes dos arquivos no início do script.

```bash
entrada="video01.mkv"
legenda="legenda01.ass"
temp="temp01.ass"
saida="video01_softsub.mkv"
```

As alterações nos caminhos podem ser feitas em um único local.

Utilize aspas duplas nas expansões, como `"$entrada"` e `"$legenda"`, para preservar espaços e caracteres especiais.

## Para saber mais

- [Documentação principal do FFmpeg](https://ffmpeg.org/ffmpeg.html)
- [Manual de referência do GNU Bash](https://www.gnu.org/software/bash/manual/bash.html)
- [Manual do GNU sed](https://www.gnu.org/software/sed/manual/sed.html)

> 📌 Os exemplos utilizam nomes de arquivos fictícios, como `video01.mkv` e `legenda01.ass`. Substitua-os pelos caminhos e arquivos utilizados em cada operação.
