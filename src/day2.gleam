// Day 2, 2026

import gleam/list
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

type Parsed {
  Success(rest: String, parsed: List(Int))
  Done(parsed: List(Int))
  Fail
}

fn parse_loop(prev: Parsed) -> Parsed {
  case prev {
    Success(input, acc) -> {
      let parsed = case input {
        "r" <> rest -> Success(rest, list.prepend(acc, 0))
        "o" <> rest -> Success(rest, list.prepend(acc, 1))
        "y" <> rest -> Success(rest, list.prepend(acc, 2))
        "g" <> rest -> Success(rest, list.prepend(acc, 3))
        "b" <> rest -> Success(rest, list.prepend(acc, 4))
        "v" <> rest -> Success(rest, list.prepend(acc, 5))
        "" -> Done(acc)
        _ -> Fail
      }
      parse_loop(parsed)
    }
    prev -> prev
  }
}

fn parse(input: String) -> Result(List(Int), Nil) {
  case parse_loop(Success(input, list.new())) {
    Done(parsed) -> Ok(parsed)
    _ -> Error(Nil)
  }
}

pub fn part1(input: String) -> String {
  echo input
  |> string.trim
  |> parse

  ""
}

// pub fn part2(input: String) -> String {
//   todo
// }
