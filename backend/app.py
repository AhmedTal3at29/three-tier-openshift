from flask import Flask, request, jsonify
import psycopg2, redis, os

app = Flask(__name__)

# Database Connection
def get_db_connection():
    conn = psycopg2.connect(
        host="postgres",
        user="postgres",
        password=os.getenv('DB_PASS'),
        dbname="postgres"
    )
    return conn

# Initialize DB Table
def init_db():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id SERIAL PRIMARY KEY,
                username VARCHAR(50) UNIQUE,
                password VARCHAR(50)
            );
        """)
        conn.commit()
        cur.close()
        conn.close()
        print("Database initialized successfully.")
    except Exception as e:
        print(f"DB Init Error: {e}")

# Redis Connection
r = redis.Redis(
    host='redis',
    port=6379,
    password=os.getenv('REDIS_PASS')
)

# Run DB Init on Startup
init_db()

@app.route('/api/signup', methods=['POST'])
def signup():
    user = request.form['username']
    pw = request.form['password']
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("INSERT INTO users (username, password) VALUES (%s, %s)", (user, pw))
        conn.commit()
        cur.close()
        conn.close()

        r.set(user, "active")

        return f"<h2 style='color:green'>Success! User {user} registered.</h2>"
    except Exception as e:
        return f"<h2 style='color:red'>Error: {e}</h2>"


@app.route('/api/signin', methods=['POST'])
def signin():
    user = request.form['username']
    pw = request.form['password']

    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("SELECT * FROM users WHERE username=%s AND password=%s", (user, pw))
    account = cur.fetchone()
    cur.close()
    conn.close()

    if account:
        return f"<h2 style='color:green'>Welcome back {user}</h2>"
    else:
        return "<h2 style='color:red'>Invalid credentials</h2>"


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
