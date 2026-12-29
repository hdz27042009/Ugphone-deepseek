#!/data/data/com.termux/files/usr/bin/bash

echo "=== 1. Cap nhat va cai dat Ollama + Cloudflared ==="
pkg update -y
pkg upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"
pkg install ollama cloudflared -y

echo "=== 2. Va loi duong dan & Khoi dong Ollama ==="
mkdir -p ~/build/lib && ln -sfn $PREFIX/lib/ollama ~/build/lib/ollama
pkill ollama 2>/dev/null
OLLAMA_ORIGINS="*" OLLAMA_HOST=0.0.0.0:11434 nohup ollama serve > ~/ollama.log 2>&1 &
sleep 5

echo "=========================================="
echo "CHON MODEL DE CHAY:"
echo "1. qwen2.5-coder:1.5b (Sieu nhanh, nhe may)"
echo "2. qwen2.5-coder:3b   (Can bang code Roblox + toc do)"
echo "3. deepseek-r1:1.5b   (Suy luan logic, nhe may)"
echo "4. phi4-mini          (Thong minh, hoi cham)"
echo "5. Tu nhap ten model bat ky"
echo "=========================================="
read -p "Nhap so (1-5): " choice < /dev/tty

case $choice in
  1) MODEL="qwen2.5-coder:1.5b" ;;
  2) MODEL="qwen2.5-coder:3b" ;;
  3) MODEL="deepseek-r1:1.5b" ;;
  4) MODEL="phi4-mini" ;;
  5) read -p "Nhap ten tag model (vd: qwen3:4b): " MODEL < /dev/tty ;;
  *) MODEL="qwen2.5-coder:1.5b" ;;
esac

echo "=== 3. Dang tai va toi uu toc do cho $MODEL ==="
ollama pull $MODEL
echo -e "FROM $MODEL\nPARAMETER num_ctx 2048\nPARAMETER num_thread 6" > ~/Modelfile
ollama create roblox-ai -f ~/Modelfile

echo "=== 4. Mo link API cong khai ==="
pkill cloudflared 2>/dev/null
nohup cloudflared tunnel --url http://localhost:11434 > ~/cf.log 2>&1 &
sleep 8

echo "=========================================="
echo "LINK API CUA BAN (Them /v1 vao cuoi):"
grep -o 'https://[-a-z0-9]*\.trycloudflare\.com' ~/cf.log | head -n 1
echo "Model ID dien vao ChatBox: roblox-ai"
echo "=========================================="
