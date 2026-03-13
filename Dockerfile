FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1

WORKDIR /app

RUN pip install --no-cache-dir mem0-mcp-server

ENV PORT=8081

EXPOSE 8081

CMD ["python", "-m", "mem0_mcp_server.http_entry"]
