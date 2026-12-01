let
  s = builtins.readFile ../inputs/1.in;
  pkgs = import <nixpkgs> { };
  inherit (pkgs) lib;
  insert =
    list: x:
    if list == [ ] then
      [ ]
    else
      let
        h = builtins.head list;
        tail = builtins.tail list;
      in
      if x.v >= h.v then [ x ] ++ (insert tail h) else [ h ] ++ (insert tail x);
  counter =
    m: x:
    if m ? ${toString x} then
      m // { ${toString x} = m.${toString x} + 1; }
    else
      m // { "${toString x}" = 1; };
in
(builtins.foldl' (x: kv: x * (lib.toInt kv.k)) 1 (
  builtins.foldl' insert
    [
      {
        k = "!";
        v = 0;
      }
      {
        k = "!";
        v = 0;
      }
      {
        k = "!";
        v = 0;
      }
    ]
    (
      lib.mapAttrsToList
        (k: v: {
          k = k;
          v = v;
        })
        (
          builtins.foldl' counter { } (
            map lib.toInt (builtins.filter (x: x != "") (lib.strings.splitString "\n" s))
          )
        )
    )
))

#  insert =
#    list: x:
#    if list == [ ] then
#      [ ]
#    else
#      let
#        h = builtins.head list;
#        tail = builtins.tail list;
#      in
#      if x >= h then [ x ] ++ (insert tail h) else [ h ] ++ (insert tail x);

#  builtins.foldl' insert [ 0 0 0 ] (
#    map lib.toInt (builtins.filter (x: x != "") (lib.strings.splitString "\n" s))
#  )

#    acc: x:
#    if x >= builtins.elemAt acc 0 then
#      [
#        x
#        (builtins.elemAt acc 0)
#        (builtins.elemAt acc 1)
#      ]
#    else if x >= builtins.elemAt acc 1 then
#      [
#        (builtins.elemAt acc 0)
#        x
#        (builtins.elemAt acc 1)
#      ]
#    else if x >= builtins.elemAt acc 2 then
#      [
#        (builtins.elemAt acc 0)
#        (builtins.elemAt acc 1)
#        x
#      ]
#    else
#      acc
