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

  exception Config of string
  exception Illegal of int

  fun empty (cfg : { m:int, n:int, k:int }) =
    if #m cfg < 1 orelse #n cfg < 1 then raise Config "m and n must be at least 1"
    else if #k cfg < 1 then raise Config "k must be at least 1"
    else
      { cfg   = cfg
      , board = Array.array (#m cfg * #n cfg, 0)
      , turn  = X
      , count = 0
      }

  fun get (st : state) i = Array.sub (#board st, i)

  (* row and column are checked separately: a bad column would otherwise read
     a square of another row *)
  fun getRC (st : state) r c =
    let val { m, n, ... } = #cfg st
    in
      if r < 0 orelse r >= m orelse c < 0 orelse c >= n then raise Subscript
      else Array.sub (#board st, r * n + c)
    end

  fun toMove (st : state) = #turn st

  fun config (st : state) = #cfg st

  (* put the current player's mark on sq, unchecked: for squares that came from
     legalMoves *)
  fun place (st : state) sq =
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

  fun move (st : state) sq =
    if get st sq <> 0 orelse terminal st then raise Illegal sq
    else place st sq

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
      fun apply (st : state) mv = place st mv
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

  (* The same game, with every move counted, for a search that can stop early. *)
  local
    exception Stop
    structure Counted : GAME =
    struct
      type state = { st : state, nodes : int ref, maxNodes : int }
      type move = int
      fun hash _ = 0    (* never called by GameTreeSearch *)
      fun moves ({ st, ... } : state) = legalMoves st
      fun apply ({ st, nodes, maxNodes } : state) mv =
        if !nodes >= maxNodes then raise Stop
        else (nodes := !nodes + 1;
              { st = place st mv, nodes = nodes, maxNodes = maxNodes })
      fun terminal' st = terminal st
      fun terminal ({ st, ... } : state) = terminal' st
      fun eval ({ st, ... } : state) =
        case winner st of
          SOME _ => ~1000000
        | NONE   => 0
    end
    structure S = GameTreeSearch(Counted)
  in
    fun bestMoveWith { maxDepth, maxNodes } (st : state) =
      let
        val nodes = ref 0
        val root = { st = st, nodes = nodes, maxNodes = maxNodes }
        val remaining = #m (#cfg st) * #n (#cfg st) - #count st
        fun result (move, score, depth, exact) =
          { move = move, score = score, depth = depth, nodes = !nodes, exact = exact }
        (* last: result of the deepest finished search, at depth d - 1 *)
        fun deepen (d, last as (mv, score)) =
          if d > maxDepth then result (mv, score, d - 1, false)
          else
            case (SOME (S.alphaBeta d ~1000000 1000000 root) handle Stop => NONE) of
              NONE => result (mv, score, d - 1, false)
            | SOME (score', mv') =>
                (* a forced win or loss is final: deeper search cannot change it *)
                if d >= remaining orelse score' <> 0
                then result (mv', score', d, true)
                else deepen (d + 1, (mv', score'))
      in
        if terminal st then
          result (NONE, if isDraw st then 0 else ~1000000, 0, true)
        else deepen (1, (SOME (hd (legalMoves st)), 0))
      end
  end

end
