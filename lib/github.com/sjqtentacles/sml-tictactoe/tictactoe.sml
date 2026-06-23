(* tictactoe.sml

   Pure Standard ML m,n,k-game engine.
   Tic-tac-toe is the special case m=n=k=3.

   Board: integer array of size m*n (row-major: square = row*n+col).
   Cell: 0=empty, 1=X, 2=O.  State is immutable (move copies the array).
*)

structure Tictactoe :> TICTACTOE =
struct

  type config = { m : int, n : int, k : int }

  type state =
    { cfg   : { m : int, n : int, k : int }
    , board : int array
    , turn  : int
    , count : int
    }

  val X = 1
  val O = 2

  fun opp p = if p = 1 then 2 else 1

  fun empty (cfg : { m:int, n:int, k:int }) =
    { cfg   = cfg
    , board = Array.array (#m cfg * #n cfg, 0)
    , turn  = X
    , count = 0
    }

  fun get (st : state) i = Array.sub (#board st, i)

  fun getRC (st : state) r c =
    Array.sub (#board st, r * #n (#cfg st) + c)

  fun toMove (st : state) = #turn st

  fun config (st : state) = #cfg st

  fun move (st : state) sq =
    let val old = #board st
        val len = Array.length old
        val b   = Array.tabulate (len, fn i => Array.sub (old, i))
        val ()  = Array.update (b, sq, #turn st)
    in  { cfg   = #cfg st
        , board = b
        , turn  = opp (#turn st)
        , count = #count st + 1
        }
    end

  fun hasWon (st : state) p =
    let
      val cfg = #cfg st
      val m = #m cfg  val n = #n cfg  val k = #k cfg
      val b = #board st
      fun cell r c =
        if r < 0 orelse r >= m orelse c < 0 orelse c >= n then ~1
        else Array.sub (b, r * n + c)
      fun streak r c dr dc =
        let fun go r' c' cnt =
              if cell r' c' = p then go (r'+dr) (c'+dc) (cnt+1)
              else cnt
        in go r c 0 end
      fun winFrom r c =
        List.exists (fn (dr,dc) => streak r c dr dc >= k)
                    [(0,1),(1,0),(1,1),(1,~1)]
      fun checkAll r c =
        if r >= m then false
        else if c >= n then checkAll (r+1) 0
        else if winFrom r c then true
        else checkAll r (c+1)
    in checkAll 0 0 end

  fun winner (st : state) =
    if hasWon st X then SOME X
    else if hasWon st O then SOME O
    else NONE

  fun isDraw (st : state) =
    winner st = NONE andalso #count st = #m (#cfg st) * #n (#cfg st)

  fun terminal (st : state) = winner st <> NONE orelse isDraw st

  fun legalMoves (st : state) =
    if terminal st then []
    else
      let val size = #m (#cfg st) * #n (#cfg st)
      in  List.filter (fn i => Array.sub (#board st, i) = 0)
                      (List.tabulate (size, fn i => i))
      end

  fun toString (st : state) =
    let
      val m = #m (#cfg st)  val n = #n (#cfg st)
      fun cellChar 1 = "X"
        | cellChar 2 = "O"
        | cellChar _ = "."
      fun rowStr r =
        String.concat
          (List.map (fn c => cellChar (getRC st r c))
                    (List.tabulate (n, fn i => i)))
    in
      String.concatWith "\n"
        (List.map rowStr (List.tabulate (m, fn i => i))) ^ "\n"
    end

  (* ---- GAME interface for GameTreeSearch ---- *)
  local
    structure TttG : GAME =
    struct
      type state = { cfg   : { m : int, n : int, k : int }
                   , board : int array
                   , turn  : int
                   , count : int }
      type move = int
      fun hash (st : state) =
        Array.foldli (fn (i, v, acc) => acc * 3 + v + i * 7)
                     (#turn st) (#board st)
      fun moves (st : state) = legalMoves st
      fun apply (st : state) mv = move st mv
      fun terminal (st : state) = winner st <> NONE orelse isDraw st
      fun eval (st : state) =
        case winner st of
          SOME _ => ~1000000
        | NONE   => 0
    end
    structure S = GameTreeSearch(TttG)
  in
    fun bestMove (st : state) =
      if terminal st then NONE
      else
        let val remaining = #m (#cfg st) * #n (#cfg st) - #count st
        in  S.bestMove (remaining + 1) st
        end
  end

end
