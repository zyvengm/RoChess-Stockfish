"""Membentuk posisi (FEN) dari FEN, PGN, atau langkah di papan."""
import io
import chess, chess.pgn

def dari_fen(fen: str) -> chess.Board:
    board = chess.Board(fen.strip())
    if not board.is_valid():
        raise ValueError("Posisi FEN tidak legal.")
    return board

def dari_pgn(teks: str) -> list[str]:
    game = chess.pgn.read_game(io.StringIO(teks))
    if game is None or game.errors:
        raise ValueError("PGN tidak bisa dibaca.")
    board = game.board()
    fens = [board.fen()]
    for move in game.mainline_moves():
        board.push(move)
        fens.append(board.fen())
    return fens
