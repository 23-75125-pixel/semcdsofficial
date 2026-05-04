FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HOST=0.0.0.0 \
    PORT=5000 \
    SOCKETIO_ASYNC_MODE=eventlet \
    APP_TIMEZONE=Asia/Manila \
    TZ=Asia/Manila

WORKDIR /app

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libgl1 \
    libgomp1 \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY . .

RUN mkdir -p /app/database

EXPOSE 5000

CMD ["sh", "-c", "gunicorn --worker-class eventlet --workers 1 --timeout 120 --bind 0.0.0.0:${PORT:-5000} main:app"]
