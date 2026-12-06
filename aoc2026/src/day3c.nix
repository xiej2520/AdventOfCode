with builtins;
let
  lib = (builtins.getFlake "nixpkgs").lib;
  grid =
    readFile ../inputs/3.in
    |> lib.strings.trim
    |> lib.strings.splitString "\n"
    |> map lib.strings.stringToCharacters;
  trees =
    grid
    |> lib.lists.imap0 (
      i: line:
      lib.lists.imap0 (j: v: [
        i
        j
        v
      ]) line
    )
    |> map (line: line |> filter (p: elemAt p 2 == "#"))
    |> lib.lists.concatLists;
  m = length grid;
  n = length (head grid);
  isSquare =
    i: j: x: y:
    if
      (i != x || j != y)
      && (x + y - j >= 0 && x + y - j < m)
      && (y - x + i >= 0 && y - x + i < n)
      && elemAt (elemAt grid (x + y - j)) (y - x + i) == "#"
      && (y - j + i >= 0 && y - j + i < m)
      && (-x + i + j >= 0 && -x + i + j < n)
      && elemAt (elemAt grid (y - j + i)) (-x + i + j) == "#"
    then
      1
    else
      0;
  countSquares =
    trees: i: j:
    let
      countRec = (
        acc: rem:
        if rem == [ ] then
          acc
        else
          (
            let
              tree = head rem;
              next = tail rem;
              x = elemAt tree 0;
              y = elemAt tree 1;
            in
            countRec (acc + (isSquare i j x y)) next
          )
      );
    in
    countRec 0 trees;
in
foldl' (
  acc: tree:
  let
    i = elemAt tree 0;
    j = elemAt tree 1;
  in
  (acc + (countSquares trees i j))
) 0 trees
/ 4
# (i, j) (x, y)
# a = x - i, b = y - j
# (i, j)
# (i + a, j + b) = (x, y)
# (i + a + b, j + b - a) = (x + b, y - a) = (x + y - j, y - x + i)
# (i + a + b - a, j + b - a - b) = (x + y - j - x + i, y - x + i - y + j) = (y - j + i, -x + i + j)
# (i + a + b - a - b, j + b - a - b + a) = (i, j)
