// Day 2, 2026

import gleam/option
import gleam/io
import gleam/result
import gleam/string

import input

pub fn main() -> Result(Nil, Nil) {
  use input <- result.map(input.get(2, 2026))

  part1(input)
  |> string.append("Day 2, part 1:\n", _)
  |> io.println

  // part2(input)
  // |> string.append("Day 2, part 2:\n", _)
  // |> io.println
}

fn parse_loop(input: String, acc: List(Int)) -> List(Int) {
  let val = case input {
    "r" <> rest -> 0
    "o" <> rest -> 1
    "y" <> rest -> 2
    "g" <> rest -> 3
    "b" <> rest -> 4
    "v" <> rest -> 5
    _ -> -1
  }

  
}

pub fn part1(input: String) -> String {
  echo input
  |> string.trim
  |> string.to_graphemes

  ""
}

// pub fn part2(input: String) -> String {
//   todo
// }
