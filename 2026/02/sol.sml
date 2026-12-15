exception BadChar

(* yuck *)
fun colorPos c = case c of
                      #"r" => 0
                    | #"o" => 1
                    | #"y" => 2
                    | #"g" => 3
                    | #"b" => 4
                    | #"v" => 5
                    | _ => raise BadChar

(* surely there's a more elegant form of this? *)
fun getDistance startC endC =
  if startC = endC then 6
  else (colorPos endC - colorPos startC + 6) mod 6

val input =
  let
    val stream = TextIO.openIn "./input"
    val l = case TextIO.inputLine stream of
                 NONE => ""
               | SOME l => String.substring (l, 0, (size l)-1)
    val () = TextIO.closeIn stream
  in
    String.explode l
  end

fun sumDistance [] = 0
  | sumDistance colors =
  let
    fun aux start colors count = 
      case colors of
           [] => count
         | c::rest => aux c rest (count + getDistance start c)
  in
    aux #"r" colors 0
  end

val () = print ("Part 1: " ^ (Int.toString (sumDistance input)) ^ "\n")

val () =
  let
    fun getPos c = if #"r" = c then 6 else colorPos c
    val sorted = ListMergeSort.sort (fn (a, b) => getPos a < getPos b) input
  in
    print ("Part 2: " ^ (Int.toString (sumDistance sorted)) ^ "\n")
  end
