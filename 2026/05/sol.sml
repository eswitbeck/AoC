(* utils *)
fun hashTableKeys t = List.map #1 (HashTable.listItemsi t)

exception InternalUniqueTableFailure
fun unique l eq hash =
  let
    val t = HashTable.mkTable
      (hash, eq)
      ((List.length l) div 2, InternalUniqueTableFailure)
    val () = List.app (fn e => HashTable.insert t (e, true)) l
  in
    hashTableKeys t
  end

(* n must be one digit *)
fun digToChar n = String.sub (Int.toString n, 0)

fun digitLength n = if n = 0 then 1
                    else ((Real.trunc o Math.log10 o Real.fromInt) n + 1)

fun power (n, m) = 
  let 
    fun power' (l, acc) = if l = 0 then acc
                          else power' (l - 1, acc * n)
  in
    power' (m, 1)
  end

exception FailedToRead
fun readInput fileName =
  let
    val s = TextIO.openIn fileName
    val l = case TextIO.inputLine s of 
                 SOME line => line
               | NONE => raise FailedToRead
    val () = TextIO.closeIn s
  in
    l
  end


(* ops *)
exception InvalidAppend
fun append n digit = 
  let
    val str = (Int.toString digit) ^ (Int.toString n)
  in
    case Int.fromString str of
         SOME m => m
       | NONE => raise InvalidAppend
  end

fun bksp n =
  let 
    val str = Int.toString n
    val len = String.size str
  in
    case Int.fromString (String.substring (str, 0, len - 1)) of
         SOME m => m
       | NONE => 0 (* zero length str *)
  end

exception InvalidReplace
fun convert from to n =
  let 
    val str = Int.toString n
    fun replace c = if c = digToChar from
                    then digToChar to
                    else c
  in
    case Int.fromString (CharVector.map replace str) of
         SOME m => m
       | NONE => raise InvalidReplace
  end

fun octal n =
  let
    fun octal' (m, acc) =
      case (m, acc) of
        (0, []) => "0"
      | (0, _) => CharVector.fromList (List.map digToChar acc)
      | (_, _) => octal' (m div 8, (m mod 8) :: acc)
  in
    case Int.fromString(octal' (n, [])) of
         SOME m => m
       | NONE => 0
  end

fun mult n m = n * m

fun d n m = m div n


(* parsing *)
datatype Op = Duple of (int -> int -> int -> int)
            | Single of (int -> int -> int)
            | None of (unit -> int)

datatype token = Empty
               | Digit of int
               | Convert' of int * int
               | Convert of int * int
               | Mult'
               | Mult of int
               | Div'
               | Div of int
               | Bksp of int
               | Oct of int

exception FailedToParseInt
exception BadChar

fun parseCommand s =
  let
    fun parseCommand' (s, acc, index) = 
      let
        val c = String.sub (s, index)
        fun loop tok = parseCommand' (s, tok, index + 1)
      in
        case (acc, c) of 
             (Empty, #"o") => loop (Oct 1)
           | (Oct 1, #"c") => loop (Oct 2)
           | (Oct 2, #"t") => loop (Oct 3)
           | (Empty, #"b") => loop (Bksp 1)
           | (Bksp 1, #"k") => loop (Bksp 2)
           | (Bksp 2, #"s") => loop (Bksp 3)
           | (Bksp 3, #"p") => loop (Bksp 4)
           | (Empty, #"/") => loop (Div')
           | (Div', c) => loop (case Int.fromString (Char.toString c) of
                                 SOME n => Div n
                               | NONE => raise FailedToParseInt)
           | (Empty, #"*") => loop (Mult')
           | (Mult', c) => loop (case Int.fromString (Char.toString c) of
                                 SOME n => Mult n
                               | NONE => raise FailedToParseInt)
           | (Empty, c) => loop (case Int.fromString (Char.toString c) of
                                 SOME n => Digit n
                               | NONE => raise FailedToParseInt)
           | (Digit n, #"-") => loop (Convert' (n, 1))
           | (Convert' (n, 1), #">") => loop (Convert' (n, 2))
           | (Convert' (n, 2), c) => loop (case Int.fromString (Char.toString c) of
                                              SOME m => Convert (n, m)
                                            | NONE => raise FailedToParseInt)
           | (Convert (n, m), #"$") => convert n m
           | (Oct 3, #"$") => octal
           | (Digit n, #"$") => append n
           | (Div n, #"$") => d n
           | (Bksp 4, #"$") => bksp
           | (Mult n, #"$") => mult n
           | _ => raise BadChar
      end
  in
    parseCommand' (s ^ "$", Empty, 0)
  end

exception FailedToParse
fun parseInput str = 
  let 
    val tuples = CharVector.foldl
      (fn (c, (parsing, strBuffer, commands)) =>
        case (c, parsing, strBuffer) of
             (#"[", false, "") => (true, "", commands)
           | (#"]", true, _) => (false, "", (parseCommand strBuffer) :: commands)
           | (d, true, _) => (true, strBuffer ^ (Char.toString d), commands)
           | (#" ", false, _) => (false, strBuffer, commands)
           | (#"\n", false, _) => (false, strBuffer, commands)
           | _ => raise FailedToParse)
      (false, "", []) 
      str
  in
    #3 tuples
  end


val commands = (parseInput o readInput) "input"

fun possibleNumbers commands d =
  let
    (* should memoize, or at least flag and short circuit already-computed
    * entries (NB this includes depth) *)
    fun possibleNumbers' (count, acc) =
      if count = 0 then [acc]
      else acc :: List.concat
        (List.map (fn f => possibleNumbers' (count - 1, f acc)) commands)
  in
    possibleNumbers' (d, 0)
  end

val combos = possibleNumbers commands 3
val total = List.foldl (op +) 0 (unique combos (op =) Word.fromInt)
val () = print ("Part 1: " ^ (Int.toString total) ^ "\n")

exception InvalidMemo
fun possibleCappedNumbers commands len =
  let
    val memo = HashTable.mkTable
      (Word.fromInt, op =)
      (power (List.length commands, 3), InvalidMemo)
    fun possibleCappedNumbers' acc =
      if HashTable.inDomain memo acc orelse digitLength acc > len then []
      else (let
          val () = HashTable.insert memo (acc, true)
          val successors = (List.concat 
            (List.map (fn f => possibleCappedNumbers' (f acc)) commands))
        in
          if digitLength acc <= len then acc :: successors
          else successors
        end)
    in
      possibleCappedNumbers' 0
    end

val cappedCombos = possibleCappedNumbers commands 4
val cappedTotal = List.foldl (op +) 0 cappedCombos
val () = print ("Part 2: " ^ (Int.toString cappedTotal) ^ "\n")
