#!/data/data/com.termux/files/usr/bin/bash

echo "=== 1. Cap nhat va cai dat Ollama + Cloudflared ==="
pkg update -y
pkg upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"
pkg install ollama cloudflared -y

echo "=== 2. Va loi duong dan llama-server & Mo khoa CORS 403 ==="
mkdir -p ~/build/lib && ln -sfn $PREFIX/lib/ollama ~/build/lib/ollama
pkill ollama 2>/dev/null
OLLAMA_ORIGINS="*" OLLAMA_HOST=0.0.0.0:11434 nohup ollama serve > ~/ollama.log 2>&1 &
sleep 5

echo "=== 3. Tai model chuyen code Qwen2.5-Coder 3B ==="
ollama pull qwen2.5-coder:3b

echo "=== 4. Toi uu RAM cho may 6GB (gioi han context 8K) ==="
echo -e "FROM qwen2.5-coder:3b\nPARAMETER num_ctx 8192" > ~/Modelfile
ollama create roblox-coder -f ~/Modelfile

echo "=== 5. Mo link API cong khai ==="
pkill cloudflared 2>/dev/null
nohup cloudflared tunnel --url http://localhost:11434 > ~/cf.log 2>&1 &
sleep 8

echo "=========================================="
echo "LINK API CUA BAN (Copy va them /v1 vao cuoi):"
grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' ~/cf.log | head -n 1
echo "Ten model: roblox-coder (hoac qwen2.5-coder:3b)"
echo "=========================================="
