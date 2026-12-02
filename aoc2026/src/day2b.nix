let
  lib = (builtins.getFlake "nixpkgs").lib;
  s = builtins.readFile ../inputs/2.in;
  chars = lib.strings.splitString "" s;
  m = builtins.filter (x: x != null) (
    map (
      c:
      (lib.lists.findFirstIndex (x: x == c) null [
        "o"
        "y"
        "g"
        "b"
        "v"
        "r"
      ])
    ) chars
  );
  # greedy algorithm
  sorted = lib.sort (a: b: a > b) m; # go in reverse to maximize transition between color
in
builtins.foldl'
  (cur: x: {
    pos = x;
    dist = cur.dist + (if x <= cur.pos then 6 - cur.pos + x else x - cur.pos);
  })
  {
    pos = 5;
    dist = 0;
  }
  sorted

# roygbvroygbv
