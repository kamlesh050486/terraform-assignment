from flask import Flask, render_template
import requests

app = Flask(__name__)

@app.route("/", methods=["GET"])
def home():
    try:
        res = requests.get("http://express-service:3000/api")
        data = res.json()
    except:
        data = {"message": "Backend not reachable"}

    return render_template("index.html", data=data)

if __name__ == "__main__":
     app.run(host="0.0.0.0", port=5000)