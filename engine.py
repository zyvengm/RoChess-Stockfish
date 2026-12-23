"""Pembungkus Stockfish: satu proses UCI, aman dipakai banyak request."""
import os, shutil, threading
import chess, chess.engine

class Engine:
    def __init__(self):
        path = os.environ.get("STOCKFISH_PATH") or shutil.which("stockfish")
        if not path:
            raise RuntimeError("Stockfish tidak ditemukan. Set STOCKFISH_PATH.")
        self.sf = chess.engine.SimpleEngine.popen_uci(path)
        self.lock = threading.Lock()

    def analyse(self, board: chess.Board, depth=16, lines=3):
        if board.is_game_over():
            return []
        with self.lock:
            infos = self.sf.analyse(board, chess.engine.Limit(depth=depth, time=10), multipv=lines)
        result = []
        for info in infos:
            score = info["score"].white()  # selalu dari sudut pandang Putih
            pv = info.get("pv", [])
            result.append({
                "cp": score.score(), "mate": score.mate(), "depth": info.get("depth"),
                "best": board.san(pv[0]) if pv else None,
                "pv": board.variation_san(pv[:10]),
            })
        return result
