#!/bin/bash
apt update -y

# Install Python & Flask
apt install -y python3-pip
pip3 install flask

# Install Node.js
apt install -y nodejs npm

# Flask App
cat <<EOF > app.py
from flask import Flask
app = Flask(__name__)

@app.route("/")
def home():
    return "Flask Backend Running"

app.run(host="0.0.0.0", port=5000)
EOF

nohup python3 app.py &

# Express App
mkdir nodeapp
cd nodeapp

cat <<EOF > server.js
const express = require("express");
const app = express();

app.get("/", (req, res) => {
  res.send("Express Frontend Running");
});

app.listen(3000, "0.0.0.0");
EOF

npm init -y
npm install express

nohup node server.js &