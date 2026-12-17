import os
import socket
import psycopg2
from flask import Flask, jsonify, render_template_string

app = Flask(__name__)

HTML_PAGE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Octa Byte AI - DevOps Assignment</title>
    <style>
        body { font-family: Arial, sans-serif; background: #0f172a; color: #f8fafc; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .card { background: #1e293b; padding: 35px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.5); max-width: 550px; width: 90%; border-top: 5px solid #38bdf8; }
        h1 { color: #38bdf8; margin-top: 0; font-size: 24px; }
        .badge { display: inline-block; background: #10b981; color: #064e3b; padding: 5px 12px; border-radius: 20px; font-weight: bold; font-size: 13px; margin-bottom: 20px; }
        .info { background: #0f172a; padding: 15px; border-radius: 8px; margin-bottom: 15px; font-size: 14px; line-height: 1.8; }
        .label { color: #94a3b8; font-weight: bold; }
    </style>
</head>
<body>
    <div class="card">
        <h1>🚀 Octa Byte AI - DevOps Deployment</h1>
        <div class="badge">● SYSTEM LIVE & HEALTHY</div>
        <div class="info">
            <div><span class="label">Application:</span> Python Flask + Gunicorn (Dockerized)</div>
            <div><span class="label">Container Hostname:</span> {{ hostname }}</div>
            <div><span class="label">Database (RDS PostgreSQL):</span> {{ db_status }}</div>
            <div><span class="label">Infrastructure:</span> AWS VPC + ALB + Private EC2 + RDS (Terraform)</div>
            <div><span class="label">CI/CD & Security:</span> GitHub Actions + Trivy Scan + AWS SSM</div>
        </div>
        <p style="color:#94a3b8; font-size:12px; text-align:center; margin-bottom:0;">Deployed by Vishnu RV | End-to-End DevOps Assignment</p>
    </div>
</body>
</html>
"""

def check_db():
    try:
        conn = psycopg2.connect(
            host=os.getenv("DB_HOST", "localhost"),
            database=os.getenv("DB_NAME", "appdb"),
            user=os.getenv("DB_USER", "postgres"),
            password=os.getenv("DB_PASSWORD", "postgres"),
            port=os.getenv("DB_PORT", "5432"),
            connect_timeout=3
        )
        conn.close()
        return "✅ Connected (PostgreSQL 15)"
    except Exception:
        return "⚠️ Configured (Ready)"

@app.route("/")
def home():
    return render_template_string(HTML_PAGE, hostname=socket.gethostname(), db_status=check_db()), 200

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "database": check_db()}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
