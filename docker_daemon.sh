# 创建配置目录
sudo mkdir -p /etc/docker

# 写入国内镜像加速配置（使用轩辕免费源，2025年实测可用）[reference:1]
sudo tee /etc/docker/daemon.json << 'EOF'
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.nju.edu.cn",
    "https://docker.mirrors.sjtug.sjtu.edu.cn",
    "https://docker.1ms.run"
  ],
  "dns": ["8.8.8.8", "114.114.114.114"],
  "max-concurrent-downloads": 3,
  "live-restore": true
}
EOF

# 重启 Docker 使配置生效
sudo systemctl daemon-reload && sudo systemctl restart docker

# 验证加速是否生效
docker info | grep -A 3 "Registry Mirrors"