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
   - A convenience bestMove function (IDAB search)
*)

signature TICTACTOE =
sig
  (* Board dimensions and win requirement *)
  type config = { m : int, n : int, k : int }

  (* An immutable game state *)
  type state

  (* Create a fresh empty board for the given config *)
  val empty   : config -> state

  (* Cell values *)
  val X : int
  val O : int

  (* Read a cell: 0 = empty, X or O *)
  val get     : state -> int -> int          (* square index 0..m*n-1 *)
  val getRC   : state -> int -> int -> int   (* row, col *)

  (* Side to move: X moves first, then O *)
  val toMove  : state -> int

  (* Apply a move: place the current player's mark at square index sq *)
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

  (* Best move via iterative-deepening alpha-beta (NONE if terminal) *)
  val bestMove : state -> int option
end
