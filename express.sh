#!/bin/bash
apt update -y
apt install -y nodejs npm

mkdir app
cd app

cat <<EOF > server.js
const express = require("express");
const app = express();

app.get("/", (req, res) => {
  res.send("Express Frontend");
});

app.listen(3000, "0.0.0.0");
EOF

npm init -y
npm install express

nohup node server.js &