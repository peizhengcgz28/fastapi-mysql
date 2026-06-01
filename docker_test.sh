# 检查容器状态
docker-compose ps

# 测试 API
curl http://localhost:8000/
curl http://localhost:8000/health

# 预期输出：
# {"message":"Hello FastAPI + MySQL"}
# {"status":"ok","database":"connected"}