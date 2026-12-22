(* utils *)
fun array2Findi tr f reg = Array2.foldi
  tr
  (fn (i, j, e, acc) => case acc of
                             SOME el => SOME el
                           | NONE => if f (i, j, e)
                                     then SOME (i, j, e)
                                     else NONE)
  NONE
  reg

fun readInput fileName =
  let
    val stream = TextIO.openIn fileName
    fun trimLine str = String.substring (str, 0, (String.size str) - 1)
    fun readLine acc = case TextIO.inputLine stream of
                            SOME l => readLine ((trimLine l) :: acc)
                          | NONE => List.rev acc
    val lines = readLine []
    val () = TextIO.closeIn stream
  in 
    lines
  end


datatype MinPatternDP = InvalidCycle
                      | ValidCycle of char

fun minPatternLength str =
  let
    val len = String.size str
    (* dp(i, j) = str[i] aligns with cycle of len j i.e.
     * dp(i, j) valid if first period or str[i] aligns with dp(i - j - 1, j) *)
    val dp = Array2.array (len, len, InvalidCycle)
    val fullRegion = { base = dp, row = 0, col = 0, nrows = NONE, ncols = NONE }
    val () = Array2.modifyi
      Array2.ColMajor
      (fn (i, j, _) =>
        let
          val c = String.sub (str, i)
        in
          if j >= i
          then ValidCycle c
          else case (c, Array2.sub (dp, i - j - 1, j)) of
                (_, InvalidCycle) => InvalidCycle
              | (_, ValidCycle #"?") => ValidCycle c
              | (#"?", ValidCycle d) => ValidCycle d
              | (_, ValidCycle d) => if c = d
                                     then ValidCycle c
                                     else InvalidCycle
        end)
      fullRegion
    fun isValidLength n =
      Vector.all (fn p => p <> InvalidCycle) (Array2.column (dp, n))
    val minLength =
      array2Findi Array2.RowMajor (isValidLength o #2) fullRegion
  in
    case minLength of
        SOME (_, n, _) => n + 1
      | NONE => len
  end

val patterns = readInput "input"

val total = List.foldl (op +) 0 (List.map minPatternLength patterns)
val () = print ("Part 1: " ^ (Int.toString total) ^ "\n")

val concattedTotal = minPatternLength (String.concat patterns)
val () = print ("Part 2: " ^ (Int.toString concattedTotal) ^ "\n")
