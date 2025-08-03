# ─── Stage 1: Builder ───────────────────────────────────
FROM python:3.9-slim AS builder

WORKDIR /app
# 先只複製 requirements.txt，build wheel
COPY requirements.txt .
RUN pip wheel --no-cache-dir --no-deps -w wheels -r requirements.txt

# 複製原始程式
COPY . .

# ─── Stage 2: Runtime ───────────────────────────────────
FROM python:3.9-alpine

# 如果有平台相依的 C library，就在這裡安裝
RUN apk add --no-cache libc6-compat

WORKDIR /app
# 把 builder 階段的 wheel 拷過來，再安裝
COPY --from=builder /app/wheels wheels
RUN pip install --no-cache wheels/*

# 最後把程式碼也拷進來
COPY --from=builder /app/app.py .

CMD ["python", "app.py"]
