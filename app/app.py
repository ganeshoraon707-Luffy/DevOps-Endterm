from flask import Flask, jsonify
import os
import socket

app = Flask(__name__)

@app.route("/")
def home():
	return """
	<h1>DevOps Server Monitor</h1>
	<p>Application is running successfully !</p>
	<p>Server: """ + socket.gethostname() + """</p>
	<p>Powered by Flask , Gunicorn and Nginx.</p>
	"""

@app.route("/health")
def health():
	return jsonify({
		"status": "ok",
		"application": os.getenv("APP_NAME","DevOps Server Monitor")
	}), 200
