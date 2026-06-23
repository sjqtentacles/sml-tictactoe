(* examples/demo.sml — sml-tictactoe demonstration *)

fun fmtMove (NONE) = "none"
  | fmtMove (SOME m) = Int.toString m

val () =
  let
    val cfg = { m = 3, n = 3, k = 3 }
    val s0  = Tictactoe.empty cfg

    val () = print "=== Tic-Tac-Toe (3x3) ===\n"
    val () = print ("Empty board:\n" ^ Tictactoe.toString s0)
    val () = print ("Legal moves: " ^
                    Int.toString (List.length (Tictactoe.legalMoves s0)) ^ "\n")
    val () = print ("Best first move: " ^ fmtMove (Tictactoe.bestMove s0) ^ "\n")

    (* Play a perfect game *)
    fun playPerfect s =
      if Tictactoe.terminal s then s
      else case Tictactoe.bestMove s of
             NONE => s
           | SOME mv => playPerfect (Tictactoe.move s mv)
    val final = playPerfect s0
    val outcome =
      case Tictactoe.winner final of
        SOME 1 => "X wins"
      | SOME _ => "O wins"
      | NONE   => "Draw"
    val () = print ("Perfect play result: " ^ outcome ^ "\n")
    val () = print ("Final board:\n" ^ Tictactoe.toString final)

    (* Forced win in 1 *)
    val () = print "\n=== Forced win in 1 ===\n"
    val fw = List.foldl (fn (sq,s) => Tictactoe.move s sq) s0 [0,4,2]
    val () = print ("Board:\n" ^ Tictactoe.toString fw)
    val () = print ("X to move; best move: " ^ fmtMove (Tictactoe.bestMove fw) ^ "\n")

    (* 4x4, k=3 *)
    val () = print "\n=== 4x4, k=3 ===\n"
    val cfg4 = { m = 4, n = 4, k = 3 }
    val s4   = Tictactoe.empty cfg4
    val () = print ("Legal moves: " ^
                    Int.toString (List.length (Tictactoe.legalMoves s4)) ^ "\n")
    val () = print ("Best first move: " ^ fmtMove (Tictactoe.bestMove s4) ^ "\n")
  in () end
