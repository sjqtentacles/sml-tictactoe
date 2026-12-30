(* tictactoe.sig

   Pure Standard ML m,n,k-game (k-in-a-row on an m×n board).
   Tic-tac-toe is the special case m=n=k=3.

   Board squares are indexed 0..m*n-1, row-major (row 0 is the top row).
   Cell value: 0 = empty, 1 = X (first player), 2 = O (second player).

   The library exposes:
   - The board/state representation and accessor functions
   - Full legal-move generation (empty squares)
   - Win/draw/terminal detection
   - A GAME-compatible structure (MnkGame) for use with GameTreeSearch
   - A convenience bestMove function (IDAB search to the end of the game) and
     bestMoveWith, the same search with a depth and node limit
*)

signature TICTACTOE =
sig
  (* Board dimensions and win requirement *)
  type config = { m : int, n : int, k : int }

  (* An immutable game state *)
  type state

  exception Config of string   (* a config that is not a playable board *)
  exception Illegal of int     (* a move to an occupied square, or after the end *)

  (* Create a fresh empty board for the given config. Raises Config unless
     m >= 1, n >= 1 and k >= 1. *)
  val empty   : config -> state

  (* Cell values *)
  val X : int
  val O : int

  (* Read a cell: 0 = empty, X or O. Raises Subscript if the square, row or
     column is off the board. *)
  val get     : state -> int -> int          (* square index 0..m*n-1 *)
  val getRC   : state -> int -> int -> int   (* row, col *)

  (* Side to move: X moves first, then O *)
  val toMove  : state -> int

  (* Apply a move: place the current player's mark at square index sq. Raises
     Subscript if sq is off the board, and Illegal sq if it is occupied or the
     game is already over. *)
  val move    : state -> int -> state

  (* Legal moves: list of empty square indices *)
  val legalMoves : state -> int list

  (* Terminal conditions *)
  val winner  : state -> int option   (* SOME X, SOME O, or NONE *)
  val isDraw  : state -> bool
  val terminal : state -> bool

  (* Board dimensions accessor *)
  val config  : state -> config

  (* Pretty-print the board as a string *)
  val toString : state -> string

  (* Best move via iterative-deepening alpha-beta (NONE if terminal). Always
     searches to the end of the game, so it is only practical on boards of about
     4x4, k=3 and smaller, or near the end of a larger game. *)
  val bestMove : state -> int option

  (* The same search, limited: deepens one ply at a time up to maxDepth and stops
     once maxNodes moves have been tried, keeping the last completed depth.
     score is for the side to move: 1000000 a forced win, ~1000000 a forced
     loss, 0 a draw or nothing found within depth. exact means the score is the
     true value of the position. When not even depth 1 completes, depth is 0 and
     move is the first legal move; move is NONE only if the game is over. *)
  val bestMoveWith : { maxDepth : int, maxNodes : int } -> state
                     -> { move : int option, score : int, depth : int,
                          nodes : int, exact : bool }
end
