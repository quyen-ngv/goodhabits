FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
# Nothing is written at run time, so no root is needed.
USER nobody
EXPOSE 8787
# Behind a reverse proxy the caller's address comes in X-Forwarded-For.
# Set FORWARDED_ALLOW_IPS to the proxy's address so that only it is believed;
# without it only a proxy on this machine is.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8787", "--proxy-headers"]
