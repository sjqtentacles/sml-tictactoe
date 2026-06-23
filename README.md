# sml-tictactoe

[![CI](https://github.com/sjqtentacles/sml-tictactoe/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-tictactoe/actions/workflows/ci.yml)

A pure Standard ML **m,n,k-game** engine: tic-tac-toe (3×3, k=3), gomoku-like grids, and any k-in-a-row variant. Full legal-move generation, win/draw detection, and perfect-play search via the vendored `sml-gametree` iterative-deepening alpha-beta engine.

No dependencies beyond the vendored `sml-gametree`, no FFI, no threads, no clock. Byte-identical under **MLton** and **Poly/ML**.

## API

```sml
val empty      : config -> state       (* fresh board *)
val move       : state -> int -> state (* place mark at square index *)
val legalMoves : state -> int list     (* empty squares; [] when terminal *)
val winner     : state -> int option   (* SOME X, SOME O, or NONE *)
val isDraw     : state -> bool
val terminal   : state -> bool
val bestMove   : state -> int option   (* IDAB perfect play; NONE if terminal *)
val toString   : state -> string       (* ASCII board *)
val get        : state -> int -> int   (* cell by index *)
val getRC      : state -> int -> int -> int  (* cell by row, col *)
val toMove     : state -> int          (* X or O *)
val config     : state -> config       (* {m,n,k} *)
val X : int   val O : int
```

Squares are indexed row-major: `square = row * n + col`.

## Running `make example` prints:

```
=== Tic-Tac-Toe (3x3) ===
Empty board:
...
...
...
Legal moves: 9
Best first move: 0
Perfect play result: Draw
Final board:
XXO
OOX
XOX

=== Forced win in 1 ===
Board:
X.X
.O.
...
X to move; best move: 1

=== 4x4, k=3 ===
Legal moves: 16
Best first move: 0
```

Perfect play on 3×3 always yields a draw (a known game-theory result).

## Build & test

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make example
make clean
```

## Tests

**31 deterministic checks**: empty board (9 moves), config accessor, getRC, horizontal/vertical/diagonal/anti-diagonal wins, draw (full board no winner), toString, perfect play = draw, forced win-in-1 detection, 4×4 board basics.

## License

MIT. See [LICENSE](LICENSE).
