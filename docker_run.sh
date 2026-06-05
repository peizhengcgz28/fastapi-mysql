# 启用 BuildKit（大幅提升构建性能）[reference:9]
export DOCKER_BUILDKIT=1

# 停止
docker compose down

# 构建并启动
docker compose up -d --build

# 查看构建日志
docker compose logs --tail=50 app