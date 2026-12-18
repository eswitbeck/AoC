fun trimNewLine str =
  String.substring (str, 0, (String.size str - 1))

fun readInput (filename : string) : char array array = 
  let
    val s = TextIO.openIn filename
    fun readLine accum =
      case TextIO.inputLine s of
           NONE => accum
           (* kinda not into how clunky this reads *)
         | SOME l => readLine (String.explode (trimNewLine l) :: accum)
    val l = readLine []
    val () = TextIO.closeIn s
  in 
    (* also clunky. a better way to compose? *)
    Array.fromList (List.map Array.fromList (List.rev l))
  end

val input = readInput "input"

fun getGrid (grid, x, y) = Array.sub (Array.sub (grid, y), x)

(* given #"#" at (x1, y) and (x2, y) *)
fun isSquare (grid, w, h, x1, x2, y) =
  let
    val length = x2 - x1
    val inBounds = w - x1 > length andalso h - y > length
  in 
    inBounds andalso #"#" = getGrid (grid, x1, y+length)
             andalso #"#" = getGrid (grid, x2, y+length)
  end

(* world's ugliest for loop -- proooobably better to do as a fold? *)
fun countSquares grid =
  let
    val h = Array.length grid
    val w = Array.length (Array.sub (grid, 0))
    fun countRightmost (y, j, x1, count) =
      if j >= w then count
      else if #"#" = getGrid (grid, j, y) andalso isSquare (grid, w, h, x1, j, y)
      then countRightmost (y, j+1, x1, count +1)
      else countRightmost (y, j+1, x1, count)
    fun aux (i, j, count) =
      if i >= h then count
      else if j >= w then aux (i + 1, 0, count)
      else if #"#" <> getGrid (grid, j, i) then aux (i, j + 1, count)
      else aux (i, j + 1, count + countRightmost (i, j + 1, j, 0))
  in
    aux (0, 0, 0)
  end

val () = print ("Part 1: " ^ Int.toString (countSquares input) ^ "\n")

fun inbounds (w, h, (x, y)) =
  x >= 0 andalso x < w andalso
  y >= 0 andalso y < h

fun pairToString (x, y) = "(" ^ Int.toString x ^ ", " ^ Int.toString y ^ ")"

fun isSquareV2 (grid, w, h, (x1, y1), (x2, y2)) =
  let
    val xDiff = x2 - x1
    val yDiff = y2 - y1
    fun shift (x, y) = (x - yDiff, y + xDiff)
    val (x3, y3) = shift (x1, y1)
    val (x4, y4) = shift (x2, y2)
  in
    inbounds (w, h, (x3, y3))
    andalso inbounds (w, h, (x4, y4))
    andalso #"#" = getGrid (grid, x3, y3)
    andalso #"#" = getGrid (grid, x4, y4)
  end

fun countSquaresV2 grid = 
  let
    val h = Array.length grid
    val w = Array.length (Array.sub (grid, 0))
    fun countRightmost (i, j, x1, y1, count) =
      if i >= h then count
      else if j >= w then countRightmost (i + 1, x1 + 1, x1, y1, count)
      else if #"#" <> getGrid (grid, j, i)
        then countRightmost (i, j + 1, x1, y1, count)
      else if isSquareV2 (grid, w, h, (j, i), (x1, y1))
        then countRightmost (i, j + 1, x1, y1, count + 1)
      else countRightmost (i, j + 1, x1, y1, count)
    fun aux (i, j, count) =
      if i >= h then count
      else if j >= w then aux (i + 1, 0, count)
      else if #"#" <> getGrid (grid, j, i) then aux (i, j + 1, count)
      else aux (i, j + 1, count + countRightmost (i, j + 1, j, i, 0))
  in
    aux (0, 0, 0)
  end

val () = print ("Part 2: " ^ Int.toString (countSquaresV2 input) ^ "\n")
