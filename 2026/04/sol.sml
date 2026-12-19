 (* HELL *)

(* each inst is short --
* but seems like you need to buffer a pattern in memory, confirming that all
* future indices work?
*
* maybe can backtrack a finder
* start at 1
* search until something breaks
* gen the min req length for that and a new pattern
* &c until done
*
* seems like recursive? 
*
* str pattern
*
* struct pattern? map i => char
*   (len of pattern = max(1, max i in map keys))
*
* matchesString str pattern =
*   fold across i in map
*     for every index < size string either absent (wildcard)
*       or matches
*
* fun mapSize map =
*   max (1, max i in map keys)
*
* no, better to fold across str
*   but how to know what to mod?
*     for each c in str
*       iterLen = floor c_i / mapSize
*         j = c_i mod iterLen
*           return null j || map[j] = c
*
*  a?ac -> 
*   test ?
*     fails on a, 0
*     (add a to 0)
*   test a
*     fails on c, 3
*     (add c to ...?)
*     (min(prime factor i + 1) | greater than size) - 1
*       min prime factor > length?
*       ... but this is wrong?
*)

(* rgbrgbrbgr crashes... *)
val input = ["rgbrgbrgbr", "?rv" , "o??v???y", "??bg?v??", "??b?????",
"???"] 

(* Ugh. Caved to find this bc the docs I found were out of date.
 * apparently could have folded straight from the table *)
fun listKeys ht = List.map #1 (HashTable.listItemsi ht)

fun patternLength pattern =
  Int.max(1, List.foldl Int.max 0 (listKeys pattern) + 1)

fun patternIndex pattern i = i mod Int.max(patternLength pattern, 1)

fun isPrime n =
  let
    val cap = (Real.floor o Math.sqrt o Real.fromInt) n
    fun aux acc =
      if acc > cap then true
      else if 0 = (n mod acc) then false
      else aux (acc+1)
  in
    aux 2
  end

fun lowestPrime n =
  let
    fun aux acc = if isPrime acc andalso 0 = (n mod acc)
              then acc
              else aux (acc+1)
  in
    if n=1 then 1 else aux 2
  end

fun primeFactors n =
  let
    fun aux (remaining, factors) =
      if 1 = remaining
      then List.rev factors
      else
        let
          val firstFactor = lowestPrime remaining
        in
          aux (remaining div firstFactor, firstFactor :: factors)
        end
  in
    if n=1 then [1] else aux (n, [])
  end

fun matchesString str pattern =
  CharVector.foldli
    (fn (i, c, accum) =>
      let
        val () = print ((Int.toString i) ^ 
          ", pLen: " ^ (Int.toString (patternLength pattern)) ^
          ", " ^ (Char.toString c) ^
        "\n")
        val j = patternIndex pattern i
        val patternColor = HashTable.find pattern j
        val c2 = case patternColor of
                     NONE => "<not found>"
                   | SOME c => Char.toString c
        val () = print ("Lookup @ " ^ (Int.toString j) ^ ": " ^ c2 ^ "\n")
      in
        case accum of
             SOME _ => accum
           | NONE => (if (#"?" = c
                                orelse (case patternColor of
                                          NONE => false
                                        | SOME color => color = c))
                      then NONE
                      else SOME (c, i))
      end)
    NONE
    str

fun addToPattern (pattern, i, c) = 
  (
  print ("adding to p: " ^ (Int.toString i) ^ ", " ^ (Char.toString c) ^ "\n");
  HashTable.insert pattern (i, c); pattern)

exception MissingKey

exception NoValidFactor

fun countInstructions str =
  let
    val matchingPattern = CharVector.foldli 
      (fn (i, c, p) => (print "\n";
      case matchesString str p
        of NONE => p
         | SOME (failingC, failingI) => (
             let 
               val () = print "Didn't match\n"
               val j = List.find
                 (* sorted, so lowest to work is in *)
                 (fn n => not (HashTable.inDomain p (n-1)))
                 (primeFactors (failingI+1))
               val () = print (case j of
                                    NONE => "NONE\n"
                                  | SOME n => "Insert " ^
                                  (Int.toString (n -1)) ^ " (failingI at " ^
                                  (Int.toString failingI) ^ ")\n")
             in
               if #"?" = failingC
               then p
               else case j of
                  SOME n => addToPattern (p, n - 1, failingC)
                | NONE => raise NoValidFactor (* impossible? *)
             end)))
      (HashTable.mkTable
        (Word.fromInt, op =)
        (String.size str, MissingKey))
       str
  in
    patternLength matchingPattern
  end

fun count patterns =
  List.foldl (fn (word, c) => c + countInstructions word) 0 input

val () = print ((Int.toString (count input)) ^ "\n")
