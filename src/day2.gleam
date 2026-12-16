// Day 2, 2026

import gleam/int
import gleam/list
import gleam/io
import gleam/result
import gleam/string

import input

pub fn main() -> Result(Nil, Nil) {
  use input <- result.try(input.get(2, 2026))
  use part1_ans <- result.map(part1(input))
  io.println("Day 2, part 1:\n" <> part1_ans)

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
        "" -> Done(list.reverse(acc))
        _ -> Fail
      }
      parse_loop(parsed)
    }
    prev -> prev
  }
}

fn parse(input: String) -> Result(List(Int), Nil) {
  let init = Success(string.trim(input), list.new())
  case parse_loop(init) {
    Done(parsed) -> Ok(parsed)
    _ -> Error(Nil)
  }
}

fn mod1(x: Int, mod: Int) -> Result(Int, Nil) {
  case int.modulo(x, mod) {
    Ok(0) -> Ok(mod)
    other -> other
  }
}

pub fn part1(input: String) -> Result(String, Nil) {
  use parsed <- result.try(parse(input))
  list.window_by_2(list.prepend(parsed, 0))
  |> list.map(fn (pair) {
    mod1(pair.1 - pair.0, 6)
  })
  |> result.all
  |> result.map(int.sum)
  |> result.map(int.to_string)
}

// pub fn part2(input: String) -> String {
//   todo
// }
