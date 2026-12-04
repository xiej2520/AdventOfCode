let
  lib = (builtins.getFlake "nixpkgs").lib;
  trees =
    builtins.readFile ../inputs/3.in
    |> lib.strings.trim
    |> lib.strings.splitString "\n"
    |> map lib.strings.stringToCharacters
    |> lib.lists.imap0 (
      i: line:
      lib.lists.imap0 (j: v: [i j v]) line
    )
    |> map (line: line |> builtins.filter (p: builtins.elemAt p 2 == "#"))
    |> map (
      line: line |> builtins.foldl' (
        trees: loc:
        trees // {${toString (builtins.elemAt loc 1)} = (builtins.elemAt loc 0);}
        # every line is nonempty
      ) { }
    );
  isSquare =
    trees: i: j: x: y:
    if
      i < x
      && j < y
      && i - x == j - y
      && (builtins.elemAt trees i) ? ${builtins.toString y}
      && (builtins.elemAt trees x) ? ${builtins.toString j}
    then 1 else 0;
  countSquares =
    trees: i: j:
    builtins.foldl' (
      acc: row:
      builtins.foldl'
        (
          acc: tree:
          let
            x = builtins.elemAt tree 0;
            y = builtins.elemAt tree 1;
          in
          acc + #(lib.traceSeq [[i j] [x y] (isSquare trees i j x y)]
          (isSquare trees i j x y)
          #)
        )
        acc
        (lib.mapAttrsToList (j: i: [i (lib.toInt j)]) row)
    ) 0 trees;
in
builtins.foldl' (
  acc: row:
  builtins.foldl'
    (
      acc: tree:
      let
        i = builtins.elemAt tree 0;
        j = builtins.elemAt tree 1;
      in
      (acc + (countSquares trees i j))
    )
    acc
    (lib.mapAttrsToList (j: i: [i (lib.toInt j)]) row)
) 0 trees
