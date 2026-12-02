Advent of Code 2026 - COBOL edition
===

My go at the [Advent of Code](https://adventofcode.com) this year. Giving it
a shot at in COBOL as I like it. Unfortunately I do not have my own IBM Mainframe
(yet) so I will be using GnuCOBOL with the IBM standard which will probably be
close enough. No AI will be used in this project as that takes the fun out of
recreational programming in my opinion.

# Development

I use nix flakes to define the development environment so activate it with

```shell
nix develop
```

and then compile, test or run it with the make targets. If you don't have or
use nix you can just install GnuCOBOL and make as you normally would, you got
this! The inputs for the puzzles go in the `inputs/` directory and should be 
named day01.txt etc.

```shell
# Build a single day's source but don't run
make build-day01

# Run a day's solution against the example input (builds source if needed)
make test-day01

# Run a day's solution against the user specific input (builds source if needed)
make run-day01
```

