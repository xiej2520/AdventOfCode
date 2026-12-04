let
  lib = (builtins.getFlake "nixpkgs").lib;
in
builtins.readFile ../inputs/2.in
|> lib.strings.trim
|> lib.strings.stringToCharacters
|> map (c: (lib.lists.findFirstIndex (x: x == c) null ["o" "y" "g" "b" "v" "r"]))
|> lib.sort (a: b: a > b)
|> builtins.foldl'
    (cur: x: {
      pos = x;
      dist = cur.dist + (6 - lib.mod (cur.pos - x) 6);
    })
    { pos = 5; dist = 0; }
|> (x: x.dist)

# (if x <= cur.pos then 6 - cur.pos + x else x - cur.pos)
# 
# 6 - (6 - x) % 6
# 
#|> builtins.foldl'
#    (cur: x: {
#      pos = x;
#      dist = cur.dist + (6 - lib.mod (cur.pos - x) 6);
#    })
#    { pos = 5; dist = 0; }

# 5761

/*
let
  lib = (builtins.getFlake "nixpkgs").lib;
in
builtins.readFile ../inputs/2.in
|> lib.strings.splitString ""
|> map (c: (lib.lists.findFirstIndex (x: x == c) null ["o" "y" "g" "b" "v" "r"]))
|> builtins.filter (x: x != null)
|> lib.sort (a: b: a > b)
|> builtins.foldl'
    (cur: x: {
      pos = x;
      dist = cur.dist + (if x <= cur.pos then 6 - cur.pos + x else x - cur.pos);
    })
    {pos = 5; dist = 0;}
|> (x: x.dist)
*/

