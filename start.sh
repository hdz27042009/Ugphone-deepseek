#!/data/data/com.termux/files/usr/bin/bash

echo "=== 1. Cap nhat va cai dat Ollama + Cloudflared ==="
pkg update -y && pkg upgrade -y
pkg install ollama cloudflared -y

echo "=== 2. Khoi dong Ollama server ngam ==="
nohup ollama serve > ollama.log 2>&1 &
sleep 5

echo "=== 3. Tai model DeepSeek-R1 1.5B ==="
ollama pull deepseek-r1:1.5b

echo "=== 4. Mo link API cong khai ==="
echo "Copy dong link duoi day (ket thuc bang .trycloudflare.com) va them /v1 vao cuoi:"
cloudflared tunnel --url http://localhost:11434
