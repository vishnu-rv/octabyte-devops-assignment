FROM python:3.11-slim
WORKDIR /app
RUN useradd -m appuser
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER appuser
EXPOSE 80
CMD ["gunicorn", "--bind", "0.0.0.0:80", "src.app:app"]
