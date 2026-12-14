fun readLines fileName =
  let
    val stream = TextIO.openIn fileName
    fun stripEnd str = String.substring (str, 0, (size str) - 1)
    fun aux accum = case TextIO.inputLine stream of
                         NONE => List.rev accum
                       | SOME line => aux ((stripEnd line) :: accum)
    val lines = aux [];
  in
    TextIO.closeIn stream;
    lines
  end

fun incCount table n =
  case HashTable.find table n of
       NONE => (HashTable.insert table (n, 1); table)
     | SOME count => (HashTable.insert table (n, count+1); table)

exception NotFound

val () =
  let
    val numbers = List.mapPartial Int.fromString (readLines "./input")
    val t = HashTable.mkTable
      (Word.fromInt, op =)
      (List.length numbers, NotFound)
    val counts = List.foldl (fn (n, accum) => incCount accum n) t numbers
    val sorted =
      let
        val pairs = ListMergeSort.sort
          (fn ((n, c), (n2, c2)) => c < c2)
          (HashTable.listItemsi counts)
      in
        List.map #1 pairs
      end
    val revSorted =
      let
        val pairs = ListMergeSort.sort
          (fn ((n, c), (n2, c2)) => c > c2)
          (HashTable.listItemsi counts)
      in
        List.map #1 pairs
      end
    fun firstThreeMult l = List.foldl (op *) 1 (List.take (l, 3))
  in
    print ("Part 1: " ^ (Int.toString (firstThreeMult sorted)) ^ "\n");
    print ("Part 2: " ^ (Int.toString (firstThreeMult revSorted)) ^ "\n")
  end
