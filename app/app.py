from flask import Flask
import socket
import os

app = Flask(__name__)

@app.route('/')
def hello():
    # Возвращает имя пода, чтобы было видно, что K8s работает
    hostname = socket.gethostname()
    return f"Hello from ITMO! Pod hostname: {hostname}\n"

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
