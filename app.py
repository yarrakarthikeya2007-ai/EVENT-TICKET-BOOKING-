from flask import Flask, jsonify, request, render_template
import sqlite3
from pathlib import Path

app = Flask(__name__)
DB = Path(__file__).with_name("event_booking.db")

def connect():
    con = sqlite3.connect(DB)
    con.row_factory = sqlite3.Row
    return con

def init_db():
    with connect() as con:
        con.execute("""CREATE TABLE IF NOT EXISTS events (
            id INTEGER PRIMARY KEY, name TEXT NOT NULL, date TEXT NOT NULL,
            venue TEXT NOT NULL, price REAL NOT NULL, available INTEGER NOT NULL)""")
        con.execute("""CREATE TABLE IF NOT EXISTS bookings (
            id INTEGER PRIMARY KEY AUTOINCREMENT, event_id INTEGER NOT NULL,
            customer_name TEXT NOT NULL, quantity INTEGER NOT NULL,
            total REAL NOT NULL, status TEXT NOT NULL DEFAULT 'PENDING')""")
        count = con.execute("SELECT COUNT(*) FROM events").fetchone()[0]
        if count == 0:
            con.executemany("INSERT INTO events VALUES (?, ?, ?, ?, ?, ?)", [
                (1, "College Cultural Fest", "2026-12-20", "College Auditorium", 150.0, 100),
                (2, "Tech Workshop", "2026-12-22", "Seminar Hall", 250.0, 50)])
init_db()

@app.get("/")
def home():
    with connect() as con:
        events = con.execute("SELECT * FROM events ORDER BY date").fetchall()
    return render_template("index.html", events=events)

@app.get("/api/events")
def list_events():
    with connect() as con:
        rows = con.execute("SELECT * FROM events ORDER BY date").fetchall()
    return jsonify([dict(row) for row in rows])

@app.get("/api/events/<int:event_id>")
def event_detail(event_id):
    with connect() as con:
        row = con.execute("SELECT * FROM events WHERE id=?", (event_id,)).fetchone()
    if row is None:
        return jsonify(error="Event not found"), 404
    return jsonify(dict(row))

@app.post("/api/bookings")
def create_booking():
    data = request.get_json(silent=True) or {}
    name = str(data.get("customer_name", "")).strip()
    event_id = data.get("event_id")
    quantity = data.get("quantity")
    if not name or not isinstance(event_id, int) or not isinstance(quantity, int) or quantity <= 0:
        return jsonify(error="Provide customer_name, integer event_id, and positive integer quantity"), 400
    with connect() as con:
        con.execute("BEGIN IMMEDIATE")
        event = con.execute("SELECT * FROM events WHERE id=?", (event_id,)).fetchone()
        if event is None:
            return jsonify(error="Event not found"), 404
        if quantity > event["available"]:
            return jsonify(error="Insufficient tickets", available=event["available"]), 409
        total = quantity * event["price"]
        con.execute("UPDATE events SET available=available-? WHERE id=?", (quantity, event_id))
        cur = con.execute("INSERT INTO bookings(event_id,customer_name,quantity,total,status) VALUES(?,?,?,?,?)",
                          (event_id, name, quantity, total, "PENDING_PAYMENT"))
        booking_id = cur.lastrowid
    return jsonify(booking_id=booking_id, event_id=event_id, quantity=quantity,
                   total_amount=total, status="PENDING_PAYMENT",
                   note="Demo only: no live payment gateway is connected."), 201

@app.get("/api/bookings/<int:booking_id>")
def booking_detail(booking_id):
    with connect() as con:
        row = con.execute("SELECT * FROM bookings WHERE id=?", (booking_id,)).fetchone()
    if row is None:
        return jsonify(error="Booking not found"), 404
    return jsonify(dict(row))

if __name__ == "__main__":
    app.run(debug=True)
