import sqlite3
from flask import Flask, request, jsonify, render_template_string

#create flask
app = Flask(__name__)

DATABASE = "dog_bowl.db"

#initialize database
def init_db():
    conn = sqlite3.connect(DATABASE)

    conn.execute("""
        CREATE TABLE IF NOT EXISTS readings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            water_present INTEGER NOT NULL,
            refill_count INTEGER NOT NULL,
            timestamp TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
    """)

    conn.commit()
    conn.close()

init_db()

@app.route("/")
def home():
    return "Dog Bowl Monitoring Server is running!"

#create api endpoint to recieve information
@app.route("/api/water", methods=["POST"])
def receive_water_data():
    data = request.get_json()

    if not data or "water_present" not in data or "refill_count" not in data:
        return jsonify({"error": "Missing water_present or refill_count"}), 400

    water_present = data["water_present"]
    refill_count = data["refill_count"]

    print("Water status:", water_present)
    print("Refill count:", refill_count)

    #save information to DB
    conn = sqlite3.connect(DATABASE)

    conn.execute(
        "INSERT INTO readings (water_present, refill_count) VALUES (?, ?)",
        (int(water_present), refill_count)
    )

    conn.commit()
    conn.close()

    return jsonify({"message": "Data received and saved successfully"}), 200

#create dashboard route
@app.route("/dashboard")
def dashboard():
    conn = sqlite3.connect(DATABASE)
    conn.row_factory = sqlite3.Row  
                
    readings = conn.execute(
        "SELECT * FROM readings ORDER BY id DESC LIMIT 20"
    ).fetchall()   
                
    conn.close()
                
    latest = readings[0] if readings else None
    
    status = "No readings yet"
    count = "No readings yet" 
                
    if latest:
        status = "Water Present" if latest["water_present"] else "No Water"
        count = latest["refill_count"]

    html = """
    <html>
    <head>
        <title>Dog Bowl Dashboard</title>
        <style>
            body {
                font-family: Arial;
                background: #f2f4f7;
                padding: 30px;   
            }
        
            .card {
                background: white;
                padding: 20px;
                margin-bottom: 20px;
                border-radius: 10px;
            }
                
            table {
                width: 100%;
                background: white;
                border-collapse: collapse;
            }
            
            th, td {
                padding: 12px;
                border-bottom: 1px solid #ddd;
                text-align: left;
            }
        </style>
    </head>
    
    <body> 
        <h1>Dog Bowl Monitoring Dashboard</h1>

        <div class="card">
            <h2>Current Water Status</h2>
            <h3>{{ status }}</h3>

            <h2>Refill Count</h2>
            <h3>{{ count }}</h3>
        </div>

        <h2>Reading History</h2>
                        
        <table>
            <tr>
                <th>ID</th>
                <th>Water Present</th>
                <th>Refill Count</th>
                <th>Timestamp</th>
            </tr>
             
            {% for reading in readings %}
            <tr>
                <td>{{ reading['id'] }}</td>
                <td>{{ 'Yes' if reading['water_present'] else 'No' }}</td>
                <td>{{ reading['refill_count'] }}</td>
                <td>{{ reading['timestamp'] }}</td>
            </tr>
            {% endfor %}
        </table>
    </body>
    </html>
    """
        
    return render_template_string(
        html, status=status, count=count, readings=readings
    )
            
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001, debug=False)
