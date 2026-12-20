# Vídeo em português do Brasil no Codex

Na raiz da branch `codex/video-pt-br`, use o comando abaixo no terminal ou no campo de configuração do ambiente (Setup script).

```bash
bash video-kit/install.sh core
```

O perfil padrão cria um estúdio de teste com Remotion, Chromium, Piper (Faber pt_BR), FFmpeg e FFprobe. Gera um MP4 vertical de cinco segundos e verifica o vídeo e o áudio. Para repetir só o teste, use `bash video-kit/install.sh test`.

## Ambiente e arquivos

Use Linux x86-64 com glibc, Bash, curl, tar, sha256sum, Python 3 com venv, Node.js e npm. Prefira Node 22.24 ou 24. A instalação precisa de acesso à internet, bibliotecas do Chromium e espaço para os caches de npm e uv. O instalador obtém o uv se necessário e usa Python 3.12 nos ambientes virtuais.

A pasta padrão é `$HOME/.local/share/codex-video`. Para mudar, defina VIDEO_HOME antes da instalação com um caminho absoluto dedicado, fora do checkout, e mantenha o mesmo valor nas tarefas. Não use uma pasta com arquivos pessoais. O teste substitui somente os arquivos de amostra. Para criar uma fala:

```bash
export VIDEO_HOME="${VIDEO_HOME:-$HOME/.local/share/codex-video}"
export PATH="$VIDEO_HOME/bin:$VIDEO_HOME/voice/bin:$VIDEO_HOME/automation/node_modules/.bin:$PATH"
echo 'Olá, Brasil!' | piper -m "$VIDEO_HOME/models/faber.onnx" -f exemplo.wav
ffprobe -hide_banner "$VIDEO_HOME/studio/test.mp4"
```

## Módulos opcionais

Combine os nomes no mesmo comando. Exemplo:

```bash
bash video-kit/install.sh core taisly reel short
```

| Opção | O que prepara |
|---|---|
| avg | Cópia do Automated Video Generator e dependências JavaScript. Confere tsx e a entrada da CLI. |
| reel | Módulo de transições do Reel Quick, sem frontend, servidor, MongoDB ou serviços de voz. |
| taisly | CLI em bin/taisly. Testa sintaxe e ajuda. |
| money | MoneyPrinterTurbo em money-env. Testa zoom e legendas. |
| whisper | Whisper em whisper-env e modelo base em models/base.pt para CPU. |
| chatterbox | Chatterbox em chat-env e pesos em models/cb. Verifica a importação. A voz padrão do estúdio continua sendo Faber. |
| n8n | CLI em automation/node_modules/.bin/n8n. Verifica a versão. |
| short | Short Video Maker com correções locais de compatibilidade. Compila e testa com Pexels simulado. Para busca online configure PEXELS_API_KEY separadamente. |
| postiz | Dependências do Postiz, cliente Prisma e compilação do backend. PostgreSQL, Redis, Temporal e credenciais exigem configuração separada. |
| all | Tenta instalar todos os módulos em sequência. Reserve dezenas de GB e considere o limite de tempo do ambiente. |

O script encerra no primeiro erro. Depois de corrigir a causa, repita o módulo que falhou. Os forks públicos usam revisões fixadas e os arquivos de voz e transcrição têm verificação SHA-256. Algumas dependências opcionais são resolvidas durante a instalação. A instalação não inicia serviços permanentes, não conecta redes sociais, não publica conteúdo e não cria um fluxo entre os módulos. Guarde seus vídeos fora do ambiente temporário. Não salve credenciais no repositório.
