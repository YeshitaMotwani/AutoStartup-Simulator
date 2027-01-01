FROM python:3.11-slim

WORKDIR /app

COPY requirements-cpu.txt .
RUN pip install --no-cache-dir -r requirements-cpu.txt

RUN playwright install --with-deps chromium

COPY backend ./backend
COPY data ./data

RUN mkdir -p generated_decks

CMD ["sh", "-c", "uvicorn backend.main:app --host 0.0.0.0 --port ${PORT:-8000} --proxy-headers --forwarded-allow-ips='*'"]
