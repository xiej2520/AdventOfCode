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
        trees: loc: trees // { ${toString (builtins.elemAt loc 1)} = (builtins.elemAt loc 0); }
        # every line is nonempty
      ) { }
    );
  isSquare =
    trees: i: j: x: y:
    if
      (i != x || j != y)
      && (x + y - j >= 0 && x + y - j < builtins.length trees)
      && (builtins.elemAt trees (x + y - j)) ? ${builtins.toString (y - x + i)}
      && (y - j + i >= 0 && y - j + i < builtins.length trees)
      && (builtins.elemAt trees (y - j + i)) ? ${builtins.toString (-x + i + j)}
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
/ 4
# (i, j) (x, y)
# a = x - i, b = y - j
# (i, j)
# (i + a, j + b) = (x, y)
# (i + a + b, j + b - a) = (x + b, y - a) = (x + y - j, y - x + i)
# (i + a + b - a, j + b - a - b) = (x + y - j - x + i, y - x + i - y + j) = (y - j + i, -x + i + j)
# (i + a + b - a - b, j + b - a - b + a) = (i, j)
