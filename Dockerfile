FROM python:3.10-slim AS builder

# ========== 1. 配置国内镜像源（关键加速步骤）==========
# 设置 pip 使用阿里云镜像源[reference:5]
ENV PIP_INDEX_URL=https://mirrors.aliyun.com/pypi/simple/
ENV PIP_TRUSTED_HOST=mirrors.aliyun.com
ENV PIP_NO_CACHE_DIR=1

# 可选：替换 Debian apt 源为清华源，加速 apt 相关操作
RUN sed -i 's/deb.debian.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list.d/debian.sources 2>/dev/null || \
    sed -i 's/deb.debian.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list

# ========== 2. 安装系统依赖 ==========
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ========== 3. 安装 Python 依赖（利用 BuildKit 缓存）==========
WORKDIR /app
COPY requirements.txt .

# 使用 BuildKit 缓存机制，重复构建时无需重新下载
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --no-cache-dir -r requirements.txt

# ========== 4. 复制应用代码 ==========
COPY . .

# ========== 5. 最终运行阶段 ==========
FROM python:3.10-slim
WORKDIR /app

# 从 builder 阶段复制依赖和代码
COPY --from=builder /usr/local/lib/python3.10/site-packages /usr/local/lib/python3.10/site-packages
COPY --from=builder /app /app

# 暴露端口
EXPOSE 8000

# 启动命令（使用 uvicorn）
CMD ["python", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]