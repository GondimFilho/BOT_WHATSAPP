# Usa Python 3.12 (versão leve)
FROM python:3.12-slim

# 1. Instala dependências do Sistema Operacional 
# (libpq-dev é crucial para conexões Postgres/SQLAlchemy)
RUN apt-get update && apt-get install -y \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# 2. Instala o UV (o gerenciador que você usa) dentro do container
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv

WORKDIR /app

# 3. Copia SOMENTE os arquivos de dependência primeiro (para o cache do Docker ser rápido)
COPY pyproject.toml uv.lock ./

# 4. Instala as dependências usando o UV
# O comando 'export' converte o pyproject em requirements e o pip instala no sistema
RUN uv export --format=requirements-txt > requirements_temp.txt && \
    pip install --no-cache-dir -r requirements_temp.txt && \
    rm requirements_temp.txt

# 5. Copia o resto do código do bot
COPY . .

# 6. Comando para iniciar
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]