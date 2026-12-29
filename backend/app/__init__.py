import os

from flask import Flask
from flask_socketio import SocketIO


def create_app():
    app = Flask(__name__)

    # For local development with subdomains
    app.config['SERVER_NAME'] = os.environ.get('SERVER_NAME', 'localhost:5000')

    # Comma-separated web origins that may open a socket. Same origin only by default.
    origins = [o.strip() for o in os.environ.get('CORS_ORIGINS', '').split(',') if o.strip()]
    socketio = SocketIO(app, async_mode='threading', cors_allowed_origins=origins or None)

    from .routes import register_routes
    from .sockets import register_sockets

    register_routes(app)
    register_sockets(socketio)

    return app, socketio
