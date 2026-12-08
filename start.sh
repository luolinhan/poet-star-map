#!/bin/bash

# 诗人星图 - 启动脚本

echo "🌟 诗人星图 - 启动服务"

# 进入项目目录
cd "$(dirname "$0")"

# 停止旧进程
pkill -f "http.server 8081" 2>/dev/null
pkill -f "cloudflared.*8081" 2>/dev/null

# 启动本地 HTTP 服务器
echo "📡 启动本地服务器 (端口 8081)..."
python3 -m http.server 8081 > /tmp/poet-star-map-http.log 2>&1 &
HTTP_PID=$!
echo "   HTTP 服务器 PID: $HTTP_PID"

# 等待服务器启动
sleep 2

# 启动 Cloudflare Tunnel
echo "🌐 启动 Cloudflare Tunnel..."
if [ ! -f /tmp/cloudflared ]; then
    echo "   下载 cloudflared..."
    curl -fsSL https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -o /tmp/cloudflared
    chmod +x /tmp/cloudflared
fi

/tmp/cloudflared tunnel --url http://localhost:8081 2>&1 | tee /tmp/poet-star-map-tunnel.log &
TUNNEL_PID=$!
echo "   Tunnel PID: $TUNNEL_PID"

# 等待 Tunnel 启动并获取 URL
sleep 5
PUBLIC_URL=$(grep -oP 'https://[\w-]+\.trycloudflare\.com' /tmp/poet-star-map-tunnel.log | head -1)

echo ""
echo "✅ 服务启动完成！"
echo ""
echo "📖 本地访问：http://localhost:8081"
if [ -n "$PUBLIC_URL" ]; then
    echo "🌍 公网访问：$PUBLIC_URL"
else
    echo "🌍 公网访问：查看 /tmp/poet-star-map-tunnel.log 获取 URL"
fi
echo ""
echo "📁 项目目录：$(pwd)"
echo ""
echo "💡 停止服务：pkill -f 'http.server 8081' && pkill -f 'cloudflared.*8081'"
