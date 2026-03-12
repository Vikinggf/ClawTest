#!/bin/bash

# Hello World 网页启动脚本
# 用法: ./start.sh [port]
# 默认端口: 8080

PORT=${1:-8080}
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HELLO_DIR="$SCRIPT_DIR/hello"

echo "========================================"
echo "  Hello World 网页服务器"
echo "========================================"
echo ""
echo "本地目录: $HELLO_DIR"
echo "服务端口: $PORT"
echo ""

# 检查 hello 目录是否存在
if [ ! -d "$HELLO_DIR" ]; then
    echo "错误: hello 目录不存在"
    exit 1
fi

# 启动 HTTP 服务器
echo "启动 HTTP 服务器..."
echo "本地访问: http://localhost:$PORT"
echo ""

# 使用 Python 启动简单 HTTP 服务器
cd "$HELLO_DIR"
python3 -m http.server "$PORT"
