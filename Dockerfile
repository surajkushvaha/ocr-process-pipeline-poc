# Multi-stage build for production-ready Flask + Angular app

# Stage 1: Build Angular Frontend
FROM oven/bun:1-alpine AS frontend-builder

WORKDIR /app/frontend

# Copy package files
COPY frontend/package.json frontend/bun.lock ./

# Install dependencies
RUN bun install --frozen-lockfile

# Copy frontend source
COPY frontend/ .

# Build Angular app for production (written to /app/dist/frontend)
RUN bun run build --configuration production

# Stage 2: Install Python dependencies
FROM python:3.13-slim AS backend-builder

WORKDIR /app

RUN pip install --no-cache-dir uv

# Install the exact versions from the lockfile into /app/.venv
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

# Stage 3: Final Runtime Image
FROM python:3.13-slim

WORKDIR /app

# Install runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 1000 --create-home app

# Copy Python dependencies from builder
COPY --from=backend-builder /app/.venv ./.venv

# Copy backend code
COPY backend/ ./backend/

# Copy built frontend from frontend-builder
COPY --from=frontend-builder /app/dist ./dist

# Create necessary directories
RUN mkdir -p /app/uploads /app/logs && chown app:app /app/uploads /app/logs

# Set environment variables
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PORT=5000

# Do not run as root
USER app

# Expose port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:5000/health || exit 1

# One worker, because Socket.IO keeps its sessions in memory
CMD ["gunicorn", "--workers", "1", "--threads", "100", "--bind", "0.0.0.0:5000", "backend.main:app"]
