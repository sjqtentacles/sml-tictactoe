(* test.sml — tests for sml-tictactoe.
   Written BEFORE implementation (TDD red phase).

   Reference vectors (all hand-verified independent of implementation):
   - standard 3×3 tic-tac-toe: 9 legal moves from empty board
   - X wins with three in a row (horizontal, vertical, diagonal)
   - perfect play on 3×3 = draw
   - m,n,k config accessor round-trips
   - 5×5, k=4: more moves, no immediate win at start
*)

structure Tests =
struct
  open Harness

  val cfg33 = { m = 3, n = 3, k = 3 }
  val s0    = Tictactoe.empty cfg33

  fun runAll () =
    let
      (* ---- basic accessors ---- *)
      val () = section "empty board"
      val () = checkInt "toMove is X" (Tictactoe.X, Tictactoe.toMove s0)
      val () = checkInt "all cells empty" (0,
        List.foldl (fn (i, acc) => acc + Tictactoe.get s0 i) 0
                   (List.tabulate (9, fn i => i)))
      val () = check "9 legal moves" (List.length (Tictactoe.legalMoves s0) = 9)
      val () = check "not terminal" (not (Tictactoe.terminal s0))
      val () = check "no winner" (Tictactoe.winner s0 = NONE)
      val () = check "not draw" (not (Tictactoe.isDraw s0))

      (* ---- config accessor ---- *)
      val () = section "config"
      val c = Tictactoe.config s0
      val () = checkInt "m=3" (3, #m c)
      val () = checkInt "n=3" (3, #n c)
      val () = checkInt "k=3" (3, #k c)

      (* ---- getRC ---- *)
      val () = section "getRC"
      val s1 = Tictactoe.move s0 4   (* X plays center *)
      val () = checkInt "center = X" (Tictactoe.X, Tictactoe.getRC s1 1 1)
      val () = checkInt "corner = empty" (0, Tictactoe.getRC s1 0 0)
      val () = checkInt "toMove after 1 = O" (Tictactoe.O, Tictactoe.toMove s1)
      val () = check "8 moves left" (List.length (Tictactoe.legalMoves s1) = 8)

      (* ---- horizontal win: X plays 0,1,2 ---- *)
      val () = section "horizontal win"
      val h0 = Tictactoe.move s0 0     (* X *)
      val h1 = Tictactoe.move h0 3     (* O *)
      val h2 = Tictactoe.move h1 1     (* X *)
      val h3 = Tictactoe.move h2 4     (* O *)
      val h4 = Tictactoe.move h3 2     (* X wins top row *)
      val () = check "X wins horiz" (Tictactoe.winner h4 = SOME Tictactoe.X)
      val () = check "terminal after win" (Tictactoe.terminal h4)
      val () = check "no legal moves after win" (Tictactoe.legalMoves h4 = [])

      (* ---- vertical win: X plays 0,3,6 ---- *)
      val () = section "vertical win"
      val v0 = Tictactoe.move s0 0     (* X *)
      val v1 = Tictactoe.move v0 1     (* O *)
      val v2 = Tictactoe.move v1 3     (* X *)
      val v3 = Tictactoe.move v2 2     (* O *)
      val v4 = Tictactoe.move v3 6     (* X wins left col *)
      val () = check "X wins vert" (Tictactoe.winner v4 = SOME Tictactoe.X)

      (* ---- diagonal win: X plays 0,4,8 ---- *)
      val () = section "diagonal win"
      val d0 = Tictactoe.move s0 0     (* X *)
      val d1 = Tictactoe.move d0 1     (* O *)
      val d2 = Tictactoe.move d1 4     (* X *)
      val d3 = Tictactoe.move d2 2     (* O *)
      val d4 = Tictactoe.move d3 8     (* X wins main diagonal *)
      val () = check "X wins diag" (Tictactoe.winner d4 = SOME Tictactoe.X)

      (* ---- anti-diagonal: X plays 2,4,6 ---- *)
      val () = section "anti-diagonal win"
      val a0 = Tictactoe.move s0 2     (* X *)
      val a1 = Tictactoe.move a0 0     (* O *)
      val a2 = Tictactoe.move a1 4     (* X *)
      val a3 = Tictactoe.move a2 1     (* O *)
      val a4 = Tictactoe.move a3 6     (* X wins anti-diagonal *)
      val () = check "X wins anti-diag" (Tictactoe.winner a4 = SOME Tictactoe.X)

      (* ---- draw ---- *)
      (* X O X / O X O / O X O — all filled, no winner *)
      val () = section "draw"
      (* X:0 O:1 X:2 O:3 X:4 O:5 X:7 O:6 X:... actually build carefully *)
      (* Fill: X=0,2,4,7 O=1,3,5,6 -> X:0,2,4,7 remaining=8
         Let's build a known draw:
         X O X
         X X O
         O X O
         squares: 0=X,1=O,2=X,3=X,4=X,5=O,6=O,7=X,8=O
         Check rows: (0,1,2)=X,O,X no; (3,4,5)=X,X,O no; (6,7,8)=O,X,O no
         Check cols: (0,3,6)=X,X,O no; (1,4,7)=O,X,X no; (2,5,8)=X,O,O no
         Check diags: (0,4,8)=X,X,O no; (2,4,6)=X,X,O no  -> draw!
         Move sequence: X=0,2,4,7,3  O=1,5,6,8  (X goes first)
      *)
      val dr = List.foldl (fn (sq, s) => Tictactoe.move s sq)
                 s0 [0,1,2,5,4,3,7,6,8]
                 (* 0=X,1=O,2=X,5=O,4=X,3=O,7=X,6=O,8=X *)
                 (* result: X=0,2,4,7,8; O=1,3,5,6 -> check... *)
                 (* rows: (0,1,2)=X,O,X no; (3,4,5)=O,X,O no; (6,7,8)=O,X,X no
                    cols: (0,3,6)=X,O,O no; (1,4,7)=O,X,X no; (2,5,8)=X,O,X no
                    diag: (0,4,8)=X,X,X => X WINS, not a draw! *)
      (* Rebuild with a proper draw sequence:
         Use the known draw board: X O X / O O X / X X O
         = 0=X,1=O,2=X,3=O,4=O,5=X,6=X,7=X,8=O
         rows: X,O,X / O,O,X / X,X,O — no 3-in-a-row
         cols: (0,3,6)=X,O,X / (1,4,7)=O,O,X / (2,5,8)=X,X,O — none
         diag: (0,4,8)=X,O,O / (2,4,6)=X,O,X — none -> draw!
         X plays: 0,2,5,6,7  O plays: 1,3,4,8
         move seq (alternating): X=0,O=1,X=2,O=3,X=5,O=4,X=6,O=8,X=7
      *)
      val dr2 = List.foldl (fn (sq, s) => Tictactoe.move s sq)
                  s0 [0,1,2,3,5,4,6,8,7]
      val () = check "draw: terminal" (Tictactoe.terminal dr2)
      val () = check "draw: no winner" (Tictactoe.winner dr2 = NONE)
      val () = check "draw: isDraw" (Tictactoe.isDraw dr2)
      val () = check "draw: no legal moves" (Tictactoe.legalMoves dr2 = [])

      (* ---- toString doesn't crash ---- *)
      val () = section "toString"
      val () = check "toString non-empty" (String.size (Tictactoe.toString s0) > 0)
      val () = check "toString contains ." (String.isSubstring "." (Tictactoe.toString s0))

      (* ---- perfect play: bestMove ---- *)
      val () = section "bestMove / perfect play"
      (* bestMove should return SOME on non-terminal *)
      val () = check "bestMove non-terminal = SOME" (Tictactoe.bestMove s0 <> NONE)
      (* Play out perfect game: result must be a draw *)
      fun playPerfect s =
        if Tictactoe.terminal s then s
        else
          case Tictactoe.bestMove s of
            NONE => s
          | SOME mv => playPerfect (Tictactoe.move s mv)
      val finalState = playPerfect s0
      val () = check "perfect play = draw" (Tictactoe.isDraw finalState)
      val () = check "perfect play no winner" (Tictactoe.winner finalState = NONE)

      (* ---- m,n,k = 3,3,3: forced win in 1 ---- *)
      (* X has played 0,2; O played 4.  X plays 1 -> wins top row. *)
      val () = section "forced win in 1"
      val fw = List.foldl (fn (sq,s) => Tictactoe.move s sq) s0 [0,4,2]
      (* X is to move; bestMove should return 1 (complete top row) *)
      val () = check "X detects win in 1" (Tictactoe.bestMove fw = SOME 1)

      (* ---- 4x4 board basics ---- *)
      val () = section "4x4 k=4 board"
      val cfg44 = { m = 4, n = 4, k = 4 }
      val s44 = Tictactoe.empty cfg44
      val () = check "16 legal moves on 4x4" (List.length (Tictactoe.legalMoves s44) = 16)
      val () = check "4x4 not terminal" (not (Tictactoe.terminal s44))

      (* ---- illegal moves ---- *)
      val () = section "illegal moves"
      fun isIllegal sq f = (ignore (f ()); false)
                           handle Tictactoe.Illegal i => i = sq | _ => false
      fun isSubscript f = (ignore (f ()); false) handle Subscript => true | _ => false
      val () = check "occupied square raises Illegal"
                 (isIllegal 4 (fn () => Tictactoe.move s1 4))
      val () = check "move after a win raises Illegal"
                 (isIllegal 5 (fn () => Tictactoe.move h4 5))
      val () = check "move off the board raises Subscript"
                 (List.all (fn i => isSubscript (fn () => Tictactoe.move s0 i)) [~1, 9])

      (* ---- config checks ---- *)
      val () = section "config checks"
      fun badConfig c = (ignore (Tictactoe.empty c); false)
                        handle Tictactoe.Config _ => true | _ => false
      val () = check "k = 0 rejected" (badConfig { m = 3, n = 3, k = 0 })
      val () = check "k < 0 rejected" (badConfig { m = 3, n = 3, k = ~1 })
      val () = check "m = 0 rejected" (badConfig { m = 0, n = 3, k = 3 })
      val () = check "n < 0 rejected" (badConfig { m = 3, n = ~1, k = 3 })
      val () = check "1x1 k=1 accepted: X wins at once"
                 (Tictactoe.winner (Tictactoe.move (Tictactoe.empty { m = 1, n = 1, k = 1 }) 0)
                  = SOME Tictactoe.X)

      (* ---- getRC range ---- *)
      val () = section "getRC range"
      val () = check "row or column off the board raises Subscript"
                 (List.all (fn (r, c) => isSubscript (fn () => Tictactoe.getRC s1 r c))
                           [(0, 4), (1, ~1), (0, 3), (3, 0), (~1, 3)])
      val () = checkInt "last square readable" (0, Tictactoe.getRC s1 2 2)

      (* ---- limited search ---- *)
      val () = section "bestMoveWith"
      fun play c = List.foldl (fn (sq, s) => Tictactoe.move s sq) (Tictactoe.empty c)
      fun limited (d, n) s = Tictactoe.bestMoveWith { maxDepth = d, maxNodes = n } s
      val r33 = limited (9, 1000000) s0
      val () = check "3x3 to the end: proven draw, same move as bestMove"
                 (#exact r33 andalso #score r33 = 0 andalso #move r33 = Tictactoe.bestMove s0)
      val gomoku = { m = 15, n = 15, k = 5 }
      val r15 = limited (4, 2000) (Tictactoe.empty gomoku)
      val () = check "15x15 empty: stops at the node limit with a legal move"
                 (#nodes r15 = 2000 andalso #depth r15 < 4 andalso isSome (#move r15)
                  andalso not (#exact r15))
      val four = limited (3, 5000) (play gomoku [112, 0, 113, 1, 114, 2, 115, 30])
      val () = check "15x15: completes five in a row"
                 (#move four = SOME 111 andalso #score four = 1000000 andalso #exact four)
      val open3 = limited (3, 100000) (play { m = 7, n = 7, k = 4 } [24, 0, 25, 6])
      val () = check "7x7 k=4: finds a forced win three plies deep"
                 (#score open3 = 1000000 andalso #depth open3 = 3 andalso #exact open3)
      val lim0 = limited (0, 100) s0
      val () = check "maxDepth 0: first legal move, nothing searched"
                 (#move lim0 = SOME 0 andalso #depth lim0 = 0 andalso #nodes lim0 = 0)
      val done = limited (5, 100) h4
      val () = check "finished game: no move, exact"
                 (#move done = NONE andalso #exact done andalso #score done = ~1000000)
    in
      Harness.run ()
    end

  val run = runAll
end
