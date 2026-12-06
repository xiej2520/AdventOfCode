#!/usr/bin/env bash

nix eval --file src/day$1.nix --extra-experimental-features pipe-operators --show-trace

