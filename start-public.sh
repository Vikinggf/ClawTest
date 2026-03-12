#!/bin/bash

# Hello World 公网访问启动脚本
# 使用 Cloudflare Tunnel 实现内网穿透
# 用法: ./start-public.sh [port]
# 默认端口: 8080

PORT=${1:-8080}
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HELLO_DIR="$SCRIPT_DIR/hello"

# 检查依赖
if ! command -v python3 &> /dev/null; then
    echo "错误: 需要 python3"
    exit 1
fi

if ! command -v cloudflared &> /dev/null; then
    echo "错误: 需要 cloudflared"
    echo "安装: https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/installation"
    exit 1
fi

# 检查 hello 目录
if [ ! -d "$HELLO_DIR" ]; then
    echo "错误: hello 目录不存在"
    exit 1
fi

echo "========================================"
echo "  Hello World 公网访问"
echo "========================================"
echo ""

# 启动 HTTP 服务器（后台）
cd "$HELLO_DIR"
python3 -m http.server "$PORT" &
HTTP_PID=$!

# 等待服务器启动
sleep 1

# 检查是否成功启动
if ! kill -0 $HTTP_PID 2>/dev/null; then
    echo "错误: HTTP 服务器启动失败"
    exit 1
fi

echo "HTTP 服务器已启动 (PID: $HTTP_PID)"
echo "本地访问: http://localhost:$PORT"
echo ""
echo "正在启动 Cloudflare Tunnel..."
echo "按 Ctrl+C 停止服务"
echo ""

# 捕获中断信号
cleanup() {
    echo ""
    echo "正在停止服务..."
    kill $HTTP_PID 2>/dev/null
    exit 0
}
trap cleanup INT TERM

# 启动 Cloudflare Tunnel
cloudflared tunnel --url "http://localhost:$PORT"
