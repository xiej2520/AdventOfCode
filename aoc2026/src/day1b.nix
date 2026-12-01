let
  pkgs = import <nixpkgs> { };
  inherit (pkgs) lib;
  s = builtins.readFile ../inputs/1.in;
  nums = map lib.toInt (builtins.filter (x: x != "") (lib.strings.splitString "\n" s));

  #cmp = (x: y: x >= y);
  cmp = (x: y: x <= y);
  #C = 0;
  C = 9223372036854775807;

  insert =
    list: x:
    if list == [ ] then
      [ ]
    else
      let
        h = builtins.head list;
        tail = builtins.tail list;
      in
      if cmp x.v h.v then [ x ] ++ (insert tail h) else [ h ] ++ (insert tail x);
  counter = # could use builtins.groupBy instead
    count: x:
    let
      s = toString x;
    in
    if count ? ${s} then count // { ${s} = count.${s} + 1; } else count // { ${s} = 1; };
in
(builtins.foldl' (x: kv: x * (lib.toInt kv.k)) 1 (
  builtins.foldl' insert
    [
      {
        k = "!";
        v = 9223372036854775807;
      }
      {
        k = "!";
        v = 9223372036854775807;
      }
      {
        k = "!";
        v = 9223372036854775807;
      }
    ]
    (
      lib.mapAttrsToList (x: count: {
        k = x;
        v = count;
      }) (builtins.foldl' counter { } (nums))
    )
))
