# Nix Lang Reference

- Nix is a **pure lazily-evaluated strongly dynamically-typed functional DSL** for the Nix package manager.
- Nix is expression-oriented, every Nix file yields a **single** expression.

```sh
nix --extra-experimental-features 'nix-command flakes' eval --expr 'true || false'

nix eval --expr '1 + 2' # 3
nix eval --json --expr '{ foo = "bar"; }' #{"foo":"bar"}
nix eval --expr 'builtins.toString 123 == toString 123'

# lib from flake (pure)
nix eval nixpkgs#lib.version
nix eval nixpkgs#lib --apply 'lib: lib.toInt "123"'
nix eval nixpkgs#lib --apply 'lib: builtins.attrNames lib' --json

# lib from flake inside --expr/--file, --impure for registry ref
nix eval --impure --expr 'let lib = (builtins.getFlake "nixpkgs").lib; in lib.toInt "123"'

# lib from NIX_PATH (impure, lib only, fast)
nix eval --impure --expr 'let lib = import <nixpkgs/lib>; in lib.toInt "123"'

# packages
nix eval nixpkgs#hello.version
nix eval --raw nixpkgs#hello

# files
nix eval --file ./file.nix --impure # in file.nix: { lib ? import <nixpkgs/lib> }: ...

nix eval --impure --expr '
  let pkgs = import <nixpkgs> { config = {}; overlays = []; };
  in pkgs.lib.toInt "123456789" == 123456789'
```

## Data Types
```nix
# comment
0    # i64
-1.1 # f64
true # bool

"string ${interpolation} \${escape}"

''
  multi line string
  <- common prefix whitespace dropped
    ''${escaped}
''

./path/to.something
./with/${interpolation}.nix
<nixpkgs> # file path from  NIX_PATH

null

{ key = "value"; foo.bar.baz = 3; } # attribute set
rec { a = 0; b = a * a; } # recursive attribute set

let foo = "bar"; in { "1.0" = 1.0; ${foo} = "bar"; }.${foo} # need interpolation for dynamic keys

[ 1 "lists" "are" 0.0 "space" "delimited" (f "applied") ]
input: output # 1 parameter function
```

## Operators
```nix
# numbers
-2
0 * 1
1 - 1
1.0 * 1.0
5 / 2 # truncating integer division
5 / 2.0 # float division
1 > 0.1 # and < >= <=, ints and floats compare

5/2.0 # path expression when no space after /
./src + "/flake.nix"

"str" + "${concat}"

[ "list" 0 ] ++ [ "concat" ]

[[]] == [[]] # == and != work on any type, deep equality for lists and sets
# boolean
true && true
true || false
!false
false -> false # ==>, equiv !a || b

# attribute set
{ a = 0; }.a or "fallback"
{ foo = "bar"; } ? foo # builtins.hasAttr
{ a = 0; b = 1; } // { a = 1; c = 2; } # union with right precedence { a = 1; b = 1; c = 2; }
```

## Variables
```nix
let a = 0; b = 1; in a * b
let a = 3; in let b = 4; a = 0; in a + b
let dash-is-valid = 4 / 0; b = 6; in b

let
  foo = "bar";
  set = { a = 3; b = 4; };
in {
  # binds attributes to same name
  inherit foo;       # foo = "bar";
  inherit (set) a b; # a = set.a; b = set.b;
}

let attrs = { a = 0; b = 1; };
in with attrs; (a * b) # brings attrs into scope, discouraged
```

## Functions
```nix
let
  sayHello = name: "Hello, " + name; # one parameter lambda function
  mult = a: b: a * b; # curried
  partial = mult 3;
  f = { a, b ? 0 }: a * b; # destructuring, b default argument 0
  g = { a, b, ... }@args: a + b; # allows more args, bind entire attr set to args (not including defaults)
  h = args@{ a, b, ... }: a * b;

  util = import ./util.nix; # evaluates util.nix and returns value
in
[
  (sayHello "x")
  (partial 5)
  (f { a = 2; })
  (g { a = 1; b = 2; c = 3; })
]

builtins.mul (builtins.add 1 2) 3
1 |> builtins.add 2 |> builtins.mul 3
builtins.mul 3 <| builtins.add 2 <| 1
```

## Control
```nix
if true then true else false # if expression

assert false -> true; "ok"

throw "recoverable"
abort "unrecoverable"
builtins.tryEval (throw "catch this")
builtins.tryEval (assert false; 1) # also catchable
```

## [`builtins` functions](https://nix.dev/manual/nix/2.28/language/builtins) 

`builtins` is always in scope, some are unprefixed: `toString`, `map`, `import`, `throw`,
`derivation`, `baseNameOf`, `dirOf`, `removeAttrs`, `fetchTarball`, `isNull`, ...
```sh
nix eval --expr 'builtins.attrNames builtins'
nix eval --expr 'map (x: x * 2) [ 1 2 3 ]'
nix eval --impure --expr 'builtins.currentSystem' # impure builtins need --impure
```
- `derivation attrs`
- `toJSON`, `fromJSON`
- Impure functions: `fetchGit`, `fetchTarball`
- `abort errMsg`
- `break v`: breakpoint in `--debugger` mode, else `v`
- `isBool`, `isInt`, `isString`, `isNull`, `isList`, `isAttrs`, `isFunction`
- `readFile` path to string
- `all`, `any`, `bitOr`, `bitXor`, `ceil`, `concatLists`, `concatMap`, `div`, `elem`,
  `elemAt`, `floor`, `match`, `mul`, `replaceStrings`, `seq`, `split`, `stringLength`,
  `sub`, `substring`, ...

```nix
let
  list = [ 0 1 2 3 ];
  set = { foo = 1; "0" = 0; };
in
[
  (builtins.isList list)
  (builtins.elemAt list 0)
  (builtins.length list)
  (builtins.head list)
  (builtins.tail list) # O(n)
  (builtins.map (x: x * 2) list)
  (builtins.filter (x: x > 1) list)
  (builtins.foldl' (x: y: x + y) 0 list == 6)
  (builtins.mapAttrs (key: value: [key (value + 1)]) set)
  (builtins.groupBy (x: toString (x / 2)) list) # { "0" = [ 0 1 ]; "1" = [ 2 3 ]; }
]
```

## `pkgs.lib`

From nixpkgs, contains a lot of useful functions and utilities for Nix.
- Flake (pure): `nixpkgs#lib` and `--apply`
- Channel/NIX_PATH: `import <nixpkgs/lib>` `--impure`
- pkgs: `(import <nixpkgs> {}).lib`

```nix
# use `nix eval --impure`
# pkgs.lib inherits builtin list functions
let
  lib = import <nixpkgs/lib>;
  list = [ 0 1 2 3 ];
in
[
  (lib.last list)
  (lib.forEach list (x: x * 2)) # map with swapped args
  (lib.foldl (x: y: x + y) 0 list)
  (lib.foldr (x: y: x + y) 0 list)
  (lib.flatten [list])
  (lib.remove 3 list)
  (lib.take 2 list == [ 0 1 ])
  (lib.drop 2 list == [ 2 3 ])
  (lib.unique (list ++ [ 3 ]) == list)
  (lib.sublist 2 1 list == [ 2 ])
  (lib.any (x: x == 2) list)
  (lib.findFirst (x: x > 0) (-1) list)
  (lib.sort (a: b: a < b) list)
  (lib.mapAttrsToList (name: value: { ${name} = value; }) { x = 1; y = 2; } == [ { x = 1; } { y = 2; } ])
  (lib.toInt "123456789" == 123456789)
]
```

`lib.strings`:
- `splitString " " "the quick brown fox" == [ "the" "quick" "brown" "fox" ]`
- `splitStringBy (prev: curr: builtins.elem curr [ " " "\n" ]) keepSplit str` split by predicate
- `join ", " [ "foo" "bar" ]`
- `stringToCharacters s` (to list of bytes)
- `stringAsChars (c: if c == "A" then "" else c)`
- `toLower`, `toUpper`
- `trim s`: trim leading and trailing " ", "\t", "\r", "\n", `trimWith { start = false; end = true; } s`
- `hasInfix`, `hasPrefix`, `hasSuffix`
- `removePrefix`, `removeSuffix`
- `replaceString "world" "nix" "Hello, world" == "Hello, nix"`,
- `replaceStrings [ "oo" "a" ] [ "a" "i" ] "foobar" == "fabir"`,
- `levenshtein`, `levenshteinAtMost`

`lib.lists`
- `all`, `any`
- `elem x list`: list membership
- `findFirst`, `findFirstIndex`: first match or default
- `flatten`: flatten recursively, use `concatLists` for one level
- `foldl`, `foldr`, `foldl'` evaluates accumulator before application to avoid overflow
- `mutuallyExclusive`: like `intersectLists a b == []` but faster
- `naturalSort`: sorts numeric parts of strings
- `partition (x: x > 2) [ 5 4 3 1 2 ] == { right = [ 5 4 3 ]; wrong = [ 1 2 ]; }`
- `range 2 4 == [ 2 3 4 ]`
- `remove 3 [ 2 3 4 3 ] == [ 2 4 ]`,
- `removePrefix [ 1 2 ] [ 1 2 3 ] == [ 3 ]`
- `replaceElemAt [ 1 2 ] 0 3 == [ 3 2 ]`,
- `replicate 3 "a" == [ "a" "a" "a" ]`,
- `reverseList`, `singleton`,
- `sort`: increasing order based on comparator, `sortOn f == sort (p: q: f p < f q)`
- `sublist` start count list
- `subtractLists a b`: remove all elements of `a` from `b`.
- `take`: first n elements, `takeEnd` last n
- `toposort :: (a -> a -> Bool) -> [a] -> ({ result :: [a]; } | { cycle :: [a]; loops :: [a]; })`,
- `unique`: remove duplicates, $O(n^2)$, `uniqueStrings` is $O(n log n)$,
- `zipLists :: [a] -> [b] -> [{ fst :: a; snd :: b; }]`, `zipListsWith`

`lib.debug`:
```nix
lib.trace { a.b.c = 3; } null
trace: { a = «thunk»; }
=> null
lib.traceSeq { a.b.c = 3; } null
trace: { a = { b = { c = 3; }; }; }
=> null

```
- `traceSeq`: `builtins.trace`, but `builtins.deepSeq` first (evaluate recursively),
  `traceSeqN`: avoid recursion.
- `traceVal 0 == 0`: `trace: 0`, `traceValSeq`
- `traceValFn :: (a -> b) -> a -> a`, `traceValFnSeq`, `traceValSeqN`, `traceValSeqFnN`

## `pkgs` and Derivations
- `pkgs` contains many functions for building Nix packages.

- A **derivation** specifies how to run an executable on inputs to produce outputs in the Nix store.
- `builtins.derivation { name = "name"; builder = "${pkgs.bash}/bin/bash"; system = builtins.currentSystem; }`
  creates a derivation. It needs to be *realized* to produce an output.
- Higher level functions such as `stdenv.mkDerivation` are usually used.

## Nix Design Patterns

- Files usually start with a function that takes dependencies instead of importing them, eg
  ```nix
  { pkgs ? import <nixpkgs> { } }:
  ```
- nixpkgs usually specifies dependencies of a file instead of taking the whole package set:
  ```nix
  { stdenv, dep1 }:
  stdenv.mkDerivation { ... }
  ```
  - Usually imported with `callPackage` function, which uses `builtins.functionArgs` to check the parameters and
    pass in the keys from its set (`pkgs` here)
  ```nix
  { pkgs ? import <nixpkgs> { } }:
  let program = pkgs.callPackage ./program.nix {};
  in ...
  ```
- **Overrides** allow overriding derivation results.
  ```nix
  someProgram.overrideAttrs(old: {
    configureFlags = (old.configureFlags or []) ++ ["--mimic-threaten-tag"];
  })
  ```
- **Overlays** allow combining overridden packages across nixpkgs.
  ```nix
  let
    overlay = (final: prev: {
      someProgram = prev.someProgram.overrideAttrs(old: {
        configureFlags = (old.configureFlags or []) ++ ["--mimic-threaten-tag"];
      });
    });
  in import <nixpkgs> { overlays = [ overlay ]; }
  ```

## Computational Complexity

[Source](https://github.com/NixOS/nix/tree/master/src/libexpr) (`eval.cc`)

- Strings are a `const char *` along with another list of store paths it references.
  - Concatenation is $O(n)$ of length of strings

- Lists are `Value **elems` along with a length.
  - Concatenation is $O(n + m)$ of the number of elements.

- Attribute sets are array lists of bindings sorted by name.
  - $O(log n)$ binary search lookup
  - `//` union is $O(n + m)$

