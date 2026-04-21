from flask import Flask
from routes import pricing_bp
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

app.register_blueprint(pricing_bp)

if __name__ == "__main__":
    app.run(debug=True)