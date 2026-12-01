with import <nixpkgs/lib>; readFile ../inputs/1.in |> splitString "\n" |> filter (x: x != "") |> map toInt |> groupBy (x: toString x) |> mapAttrsToList (x: xs: {k = x; v = length xs;} ) |> sort (x: y: x.v < y.v) |> take 3 |> map (x: toInt x.k) |> foldl' mul 1

#with import <nixpkgs/lib>; (foldl' mul 1 (map (x: toInt x.k) (take 3 (sort (x: y: x.v < y.v) (mapAttrsToList (x: xs: {k = x; v = length xs;}) (groupBy (x: toString x) (map toInt (filter (x: x != "") (splitString "\n" (readFile ../inputs/1.in))))))))))

#with import <nixpkgs> { };
#(builtins.foldl' (prod: x: prod * lib.toInt x.k) 1 (
#  lib.take 3 (
#    builtins.sort (x: y: x.v < y.v) (
#      lib.mapAttrsToList
#        (x: xs: {
#          k = x;
#          v = builtins.length xs;
#        })
#        (
#          builtins.groupBy (x: toString x) (
#            map lib.toInt (
#              builtins.filter (x: x != "") (lib.strings.splitString "\n" (builtins.readFile ../inputs/1.in))
#            )
#          )
#        )
#    )
#  )
#))

#let
#  pkgs = import <nixpkgs> { };
#  inherit (pkgs) lib;
#  s = builtins.readFile ../inputs/1.in;
#  nums = map lib.toInt (builtins.filter (x: x != "") (lib.strings.splitString "\n" s));
#  counter = lib.mapAttrsToList (x: xs: {
#    k = x;
#    v = builtins.length xs;
#  }) (builtins.groupBy (x: toString x) nums);
#  top3 = lib.take 3 (builtins.sort (x: y: x.v < y.v) counter);
#  prod = builtins.foldl' (prod: x: prod * lib.toInt x.k) 1 top3;
#in
#prod
