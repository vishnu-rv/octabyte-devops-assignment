import os
import socket
import psycopg2
from flask import Flask, jsonify, request, redirect, url_for, render_template_string

app = Flask(__name__)

def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        database=os.getenv("DB_NAME", "appdb"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", "postgres"),
        port=os.getenv("DB_PORT", "5432"),
        connect_timeout=3
    )

def init_db():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS deployment_logs (
                id SERIAL PRIMARY KEY,
                engineer_name VARCHAR(100) NOT NULL,
                note VARCHAR(255) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)
        conn.commit()
        cur.close()
        conn.close()
        return True
    except Exception:
        return False

HOME_HTML = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Octa Byte AI - DevOps Assignment</title>
    <style>
        body { font-family: Arial, sans-serif; background: #0f172a; color: #f8fafc; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .card { background: #1e293b; padding: 35px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.5); max-width: 550px; width: 90%; border-top: 5px solid #38bdf8; }
        h1 { color: #38bdf8; margin-top: 0; font-size: 24px; }
        .badge { display: inline-block; background: #10b981; color: #064e3b; padding: 5px 12px; border-radius: 20px; font-weight: bold; font-size: 13px; margin-bottom: 20px; }
        .info { background: #0f172a; padding: 15px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; line-height: 1.8; }
        .label { color: #94a3b8; font-weight: bold; }
        .btn { display: block; text-align: center; background: #38bdf8; color: #0f172a; padding: 12px; border-radius: 8px; text-decoration: none; font-weight: bold; font-size: 15px; }
        .btn:hover { background: #0284c7; color: #fff; }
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
            <div><span class="label">Infrastructure:</span> AWS VPC + ALB + Private EC2 + RDS</div>
        </div>
        <a href="/records" class="btn">Test PostgreSQL DB Storage (Page 2) →</a>
        <p style="color:#94a3b8; font-size:12px; text-align:center; margin-top:15px; margin-bottom:0;">Deployed by Vishnu RV | End-to-End DevOps Assignment</p>
    </div>
</body>
</html>
"""

RECORDS_HTML = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>RDS PostgreSQL Storage - Octa Byte AI</title>
    <style>
        body { font-family: Arial, sans-serif; background: #0f172a; color: #f8fafc; display: flex; justify-content: center; padding: 40px 15px; margin: 0; }
        .card { background: #1e293b; padding: 30px; border-radius: 12px; max-width: 600px; width: 100%; border-top: 5px solid #10b981; }
        h2 { color: #10b981; margin-top: 0; }
        input { width: 100%; padding: 10px; margin: 8px 0 15px; border-radius: 6px; border: 1px solid #334155; background: #0f172a; color: #fff; box-sizing: border-box; }
        button { width: 100%; padding: 12px; background: #10b981; color: #064e3b; border: none; border-radius: 6px; font-weight: bold; font-size: 15px; cursor: pointer; }
        button:hover { background: #059669; color: #fff; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; font-size: 14px; }
        th, td { text-align: left; padding: 10px; border-bottom: 1px solid #334155; }
        th { color: #94a3b8; }
        .back { display: inline-block; margin-top: 20px; color: #38bdf8; text-decoration: none; font-size: 14px; }
    </style>
</head>
<body>
    <div class="card">
        <h2>🗄️ AWS RDS PostgreSQL Live Storage</h2>
        <form method="POST" action="/records">
            <label>Engineer Name:</label>
            <input type="text" name="name" placeholder="e.g. Vishnu RV" required>
            <label>Deployment / Status Note:</label>
            <input type="text" name="note" placeholder="e.g. Verified Terraform + RDS integration" required>
            <button type="submit">Save Record to PostgreSQL DB</button>
        </form>
        <table>
            <tr><th>ID</th><th>Name</th><th>Note</th><th>Time (UTC)</th></tr>
            {% for row in rows %}
            <tr><td>{{ row[0] }}</td><td>{{ row[1] }}</td><td>{{ row[2] }}</td><td>{{ row[3].strftime('%H:%M:%S') }}</td></tr>
            {% else %}
            <tr><td colspan="4" style="text-align:center; color:#94a3b8;">No records yet. Add one above!</td></tr>
            {% endfor %}
        </table>
        <a href="/" class="back">← Back to Main Dashboard</a>
    </div>
</body>
</html>
"""

@app.route("/")
def home():
    status = "✅ Connected (PostgreSQL 15)" if init_db() else "⚠️ Connecting..."
    return render_template_string(HOME_HTML, hostname=socket.gethostname(), db_status=status), 200

@app.route("/records", methods=["GET", "POST"])
def records():
    init_db()
    conn = get_db_connection()
    cur = conn.cursor()
    if request.method == "POST":
        name = request.form.get("name")
        note = request.form.get("note")
        cur.execute("INSERT INTO deployment_logs (engineer_name, note) VALUES (%s, %s);", (name, note))
        conn.commit()
        cur.close()
        conn.close()
        return redirect(url_for("records"))
    cur.execute("SELECT id, engineer_name, note, created_at FROM deployment_logs ORDER BY id DESC LIMIT 10;")
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return render_template_string(RECORDS_HTML, rows=rows), 200

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "database": "connected" if init_db() else "error"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
