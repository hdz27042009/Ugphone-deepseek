#!/data/data/com.termux/files/usr/bin/bash

echo "=== 1. Cap nhat va cai dat Ollama + Cloudflared ==="
pkg update -y
pkg upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"
pkg install ollama cloudflared -y

echo "=== 2. Khoi dong Ollama server ngam ==="
nohup ollama serve > ollama.log 2>&1 &
sleep 5

echo "=== 3. Tai model chuyen code Qwen2.5-Coder 3B ==="
ollama pull qwen2.5-coder:3b

echo "=== 4. Toi uu RAM cho may 6GB (gioi han context 8K) ==="
echo -e "FROM qwen2.5-coder:3b\nPARAMETER num_ctx 8192" > Modelfile
ollama create roblox-coder -f Modelfile

echo "=== 5. Mo link API cong khai ==="
echo "Copy dong link duoi day (ket thuc bang .trycloudflare.com) va them /v1 vao cuoi:"
echo "Ten model su dung: roblox-coder (hoac qwen2.5-coder:3b)"
cloudflared tunnel --url http://localhost:11434
