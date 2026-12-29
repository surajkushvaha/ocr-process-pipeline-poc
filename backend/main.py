import os

from backend.app import constants, create_app

app, socketio = create_app()

if __name__ == "__main__":
    # Development server. Containers run this module with gunicorn instead.
    # Debug mode lets anyone who can reach the port run code, so keep it local.
    socketio.run(
        app,
        debug=os.environ.get("FLASK_DEBUG") == "1",
        host=os.environ.get("HOST", "127.0.0.1"),
        port=constants.Constants.PORT,
        allow_unsafe_werkzeug=True,
    )
