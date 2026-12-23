import atexit
import os
from flask import Flask, jsonify, request
from engine import Engine
from posisi import dari_fen, dari_pgn
import chess

app = Flask(__name__, static_url_path="")
app.config["MAX_CONTENT_LENGTH"] = 256 * 1024
engine = Engine()
atexit.register(engine.sf.quit)

@app.errorhandler(ValueError)
def salah(e):
    return jsonify(error=str(e)), 400

@app.errorhandler(413)
def terlalu_besar(_):
    return jsonify(error="Request terlalu besar."), 413

def data():
    return request.get_json(silent=True) or {}

def info(board):
    return {"fen": board.fen(), "legal": [m.uci() for m in board.legal_moves],
            "selesai": board.result() if board.is_game_over() else None}

@app.get("/health")
def health():
    return jsonify(status="ok", engine="stockfish")

@app.get("/")
def index():
    return app.send_static_file("index.html")

@app.post("/api/posisi")
def posisi():
    d = data()
    board = dari_fen(d.get("fen") or chess.STARTING_FEN)
    if d.get("move"):
        board.push_uci(d["move"])
    return jsonify(info(board))

@app.post("/api/pgn")
def pgn():
    teks = data().get("pgn", "")
    if not isinstance(teks, str) or len(teks) > 200_000:
        raise ValueError("PGN kosong atau terlalu panjang.")
    return jsonify(fens=dari_pgn(teks))

@app.post("/api/analisis")
def analisis():
    d = data()
    board = dari_fen(d.get("fen", ""))
    depth = min(max(int(d.get("depth", 16)), 1), 20)
    lines = min(max(int(d.get("lines", 2)), 1), 3)
    return jsonify(lines=engine.analyse(board, depth, lines))

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "5000")))
