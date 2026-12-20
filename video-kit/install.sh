#!/usr/bin/env bash
# Instalador para Linux x86-64. Não inicia serviços nem publica conteúdo.
set -Eeuo pipefail
umask 077
here=$(cd "$(dirname "$0")" && pwd)
root=${VIDEO_HOME:-"$HOME/.local/share/codex-video"}
case "${1:-core}" in
  -h|--help) echo "bash video-kit/install.sh [core|test|all|avg|reel|taisly|money|whisper|chatterbox|n8n|short|postiz] ..."; exit 0;;
esac
[[ $root == /* && $root != / ]] || { echo 'Use um caminho absoluto próprio em VIDEO_HOME.' >&2; exit 2; }
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Requer Linux x86-64.' >&2; exit 2; }
for tool in curl tar python3 node npm sha256sum; do
  command -v "$tool" >/dev/null || { echo "Falta instalar $tool" >&2; exit 2; }
done
mkdir -p "$root"/{src,models,bin}
cd "$root"
if command -v flock >/dev/null; then exec 9>"$root/install.lock"; flock -n 9 || { echo 'Instalação em andamento.'; exit 1; }; fi
tmp=$(mktemp -d "$root/.work-XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
trap 'echo "Falha na linha $LINENO durante $step. Corrija a causa e repita o comando." >&2' ERR
step=inicialização
export PATH="$root/bin:$PATH" UV_SYSTEM_CERTS=true UV_HTTP_TIMEOUT=300 UV_LINK_MODE=copy
export npm_config_audit=false npm_config_fund=false npm_config_prefer_offline=true
export N8N_DIAGNOSTICS_ENABLED=false NEXT_TELEMETRY_DISABLED=1
if ! command -v uv >/dev/null; then
  python3 -m venv "$root/bootstrap"
  "$root/bootstrap/bin/pip" install uv
  export PATH="$root/bootstrap/bin:$PATH"
fi
node22(){
  if [[ $(node -v) != v22.24.0 ]]; then
    npm install --prefix "$root/node22" --ignore-scripts node-linux-x64@22.24.0
    ln -sfn "$root/node22/node_modules/node-linux-x64/bin/node" "$root/bin/node"
    hash -r
  fi
  [[ $(node -v) == v22.24.0 ]]
}
envpy(){
  py="$root/$1/bin/python"
  if [[ ! -x $py ]]; then uv venv --python 3.12 "$root/$1"; fi
}
deps(){ uv pip install --python "$py" "$@"; }
fetch(){ curl -fsSL --speed-limit 1024 --speed-time 120 --retry 4 --connect-timeout 30 "$1" -o "$2"; }
download(){
  local url=$1 file=$2 sum=$3
  if [[ -f $file ]] && echo "$sum  $file" | sha256sum -c --status; then return; fi
  fetch "$url" "$tmp/model"
  echo "$sum  $tmp/model" | sha256sum -c -
  mv "$tmp/model" "$file"
}
source_at(){
  local name=$1 sha=$2 owner=${3:-brunosouza1910}
  src="$root/src/$name-$sha"
  if [[ ! -d $src ]]; then
    fetch "https://codeload.github.com/$owner/$name/tar.gz/$sha" "$tmp/source.tgz"
    mkdir "$tmp/src"
    tar -xzf "$tmp/source.tgz" --strip-components=1 --no-same-owner -C "$tmp/src"
    mv "$tmp/src" "$src"
    rm "$tmp/source.tgz"
  fi
  ln -sfnT "$src" "$root/$name"
}
core(){
  if ! node -e 'const [x,y]=process.versions.node.split(".").map(Number);process.exit((x===22&&y>=17)||x===24||x>=26?0:1)'; then node22; fi
  mkdir -p studio
  envpy voice
  deps piper-tts==1.9.2
  local url=https://huggingface.co/rhasspy/piper-voices/resolve/main/pt/pt_BR/faber/medium/pt_BR-faber-medium.onnx
  download "$url" models/faber.onnx 75e913eb463db0b6ac7ddf68d3e4c9ac19ace36dc3b710a81039b448352b8ffc
  download "$url.json" models/faber.onnx.json 6b6801319e5a70aa4d75c63343515f55d1cd671ecd1ac511586bc16216812261
  if ! command -v ffmpeg >/dev/null || ! command -v ffprobe >/dev/null; then
    npm install --prefix "$root/media" --ignore-scripts @ffmpeg-installer/linux-x64 @ffprobe-installer/linux-x64
    for b in ffmpeg ffprobe;do
      local exe="$root/media/node_modules/@$b-installer/linux-x64/$b"
      chmod +x "$exe"; ln -sfn "$exe" "$root/bin/$b"
    done
  fi
  cp "$here"/{package.json,package-lock.json,check.cjs,scene.jsx} studio/
  (cd studio
   if ! cmp -s package-lock.json .ready || ! npm ls --depth=0 >/dev/null 2>&1; then
     npm ci --ignore-scripts --include=dev
     cp package-lock.json .ready
   fi)
}
test_core(){
  mkdir -p studio/public
  echo 'Teste de vídeo com narração em português do Brasil.' | voice/bin/piper -m models/faber.onnx -f studio/public/test.wav
  (cd studio && node check.cjs)
  ffprobe -v error -show_entries stream=codec_name,duration,width,height studio/test.mp4
  ffmpeg -v error -xerror -i studio/test.mp4 -map 0:v:0 -map 0:a:0 -f null -
  echo "Teste concluído em $root/studio/test.mp4"
}
torch_cpu(){ deps --index-url https://download.pytorch.org/whl/cpu torch==2.6.0+cpu torchaudio==2.6.0+cpu; }
install_one(){
  step=$1
  echo "== $step =="
  case $1 in
    core) core; test_core ;;
    test) test_core ;;
    avg)
      source_at Automated-Video-Generator 68db464f03761ec7a2def2d722931dd636280ddb
      (cd "$src"; if [[ ! -x node_modules/.bin/tsx ]]; then npm ci --ignore-scripts --include=dev --legacy-peer-deps; fi
      node_modules/.bin/tsx --version; test -s src/cli.ts) ;;
    reel)
      source_at reel-quick aaa9150a59751b33679e69ff40d322ec63548026
      envpy reel-env
      deps moviepy==2.2.1 fastapi python-dotenv redis arq pymongo python-multipart
      (cd "$src"; "$py" -c 'from backend.objects.video_automation import VideoAutomation; assert callable(VideoAutomation._render_transitioned_output)') ;;
    taisly)
      source_at agent a93787ccc3e950139d5558edb5498713aec1fa86
      (cd "$src"; npm run check; node src/cli.js help >/dev/null)
      chmod +x "$src/src/cli.js"
      ln -sfn "$src/src/cli.js" bin/taisly ;;
    money)
      source_at MoneyPrinterTurbo 0cf43870f54b0b67e5e1b78c9e374ec0861bb641
      envpy money-env
      deps -r "$src/requirements.txt" pytest
      (cd "$src"; "$py" -m pytest -q test/services/test_image_zoom_pixel_revision_identity.py test/services/test_zoom_alpha_alignment.py test/services/test_subtitle_manual_wrap.py test/services/test_subtitle_similarity.py) ;;
    whisper)
      source_at whisper 86098128c0b4f24f0e2aa2994de830614b474227
      envpy whisper-env
      torch_cpu
      deps "$src"
      local sha=ed3a0b6b1c0edf879ad9b11b1af5a0e6ab5db9205f891f668f8b0e6c6326e34e
      download "https://openaipublic.azureedge.net/main/whisper/models/$sha/base.pt" models/base.pt "$sha"
      "$py" -c 'import whisper; whisper.load_model("models/base.pt",device="cpu")' ;;
    chatterbox)
      source_at Perth ff1c8ac55a976971245cdd53c18d6131ca00d993 resemble-ai
      source_at chatterbox ab55923c27757c90cfcc407baa57dc25a7d25217
      envpy chat-env
      torch_cpu
      "$py" - "$src/pyproject.toml" > "$tmp/requirements.txt" <<'PY'
import sys,tomllib
for dep in tomllib.load(open(sys.argv[1],"rb"))["project"]["dependencies"]:
    if not dep.startswith("resemble-perth "): print(dep)
PY
      deps -r "$tmp/requirements.txt" "$root/Perth"
      deps --no-deps "$src"
      mkdir -p models/cb
      while read -r sum file; do
        download "https://huggingface.co/ResembleAI/chatterbox/resolve/main/$file" "models/cb/$file" "$sum"
      done < "$here/chatterbox.sha256"
      "$py" -c 'from chatterbox.mtl_tts import ChatterboxMultilingualTTS' ;;
    n8n)
      node22
      npm install --prefix "$root/automation" --legacy-peer-deps n8n@2.50.16
      N8N_USER_FOLDER="$root/state" automation/node_modules/.bin/n8n --version ;;
    short)
      node22
      source_at short-video-maker 42b6ab0231f2af93b0631da20dbcbac5f46bfd2b
      (cd "$src"
       python3 "$here/patch.py"
       npm install --ignore-scripts --legacy-peer-deps --include=dev
       npm run build
       node_modules/.bin/vitest run) ;;
    postiz)
      node22
      source_at postiz-app ed3eeb6df2054dbc9697b2a525967553b471f31b
      npm install --prefix "$root/tools" pnpm@10.6.1 prisma@6.5.0
      (cd "$src"
       "$root/tools/node_modules/.bin/pnpm" install --store-dir "$root/store" --ignore-scripts --frozen-lockfile
       PRISMA_GENERATE_SKIP_AUTOINSTALL=true "$root/tools/node_modules/.bin/prisma" generate --schema libraries/nestjs-libraries/src/database/prisma/schema.prisma
       cd apps/backend
       NODE_OPTIONS=--max-old-space-size=3000 ../../node_modules/.bin/nest build) ;;
    *) echo "Opção inválida: $1" >&2; exit 2 ;;
  esac
  echo "OK: $1"
}
if (( $# == 0 )); then set -- core; fi
if [[ $1 == all ]]; then set -- core taisly reel avg money whisper short n8n postiz chatterbox; fi
for opt in "$@"; do install_one "$opt"; done
echo "Diretório: $root"
