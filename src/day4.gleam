// Day 4, 2026

// import gleam/io
// import gleam/result
// import gleam/string

import gleam/result
import gleam/set
import gleam/bool
import gleam/option
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string
import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness(4, part1, part2)
}

fn parse(input: String) -> List(Dict(String, List(Int))) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(parse_line)
}

fn parse_line(line: String) -> Dict(String, List(Int)) {
  line
  |> string.to_graphemes
  |> list.index_fold(dict.new(), fn(acc, char, i) {
    use <- bool.guard(char == "?", acc)
    dict.upsert(acc, char, fn (is) {
      list.prepend(option.unwrap(is, list.new()), i)
    })
  })
}

// we need to find the shortest repeating sequence that's compatible with the
// bits of the pattern that are specified.  the delta between any two _differet_
// colors must _not_ be divisible by the command length.
//
// partition the positions by color.  find the smallest n such that the
// partitions are disjoint, modulo n.

pub fn part1(input: String) -> Result(String, Nil) {
  parse(input)
  |> list.map(part1_loop(_, 1))
  |> list.fold(0, int.add)
  |> int.to_string
  |> Ok()
}

fn all_disjoint(partitions: List(List(Int)), mod: Int) -> Bool {
  list.map(partitions, fn (ints) {
    ints
    |> list.map(fn (i) {i % mod})
    |> set.from_list
  })
  |> list.fold(Ok(set.new()), fn(acc, ints) {
    use acc <- result.try(acc)
    case set.is_disjoint(acc, ints) {
      True -> Ok(set.union(acc, ints))
      False -> Error(Nil)
    }
  })
  |> result.is_ok
}

fn part1_loop(partitions: Dict(String, List(Int)), mod: Int) -> Int {
  let is_good = partitions
  |> dict.values
  |> all_disjoint(mod)
  
  use <- bool.guard(is_good, mod)
  part1_loop(partitions, mod + 1)
}

pub fn part2(input: String) -> Result(String, Nil) {
  let assert Ok(partitions) = input
  |> string.trim
  |> string.split("\n")
  |> string.join("")
  |> parse
  |> list.first

  // not the most efficient but gets through it in a second or so.  more
  // efficient would be to do the disjoint check while parsing one at a time.
  partitions
  |> part1_loop(1)
  |> int.to_string
  |> Ok
}
