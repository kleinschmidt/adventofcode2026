// Day 2, 2026

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/io
import gleam/result
import gleam/string

import input
import util

pub fn main() -> Result(Nil, Nil) {
  use input <- result.try(input.get(2, 2026))
  use part1_ans <- result.try(part1(input))
  io.println("Day 2, part 1:\n" <> part1_ans)

  use part2_ans <- result.try(part2(input))
  io.println("Day 2, part 2:\n" <> part2_ans)

  Ok(Nil)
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

fn dist(from: Int, to: Int) -> Int {
  // Error comes from modulo 0, we're using fixed 6 here
  let assert Ok(dist) = mod1(to - from, 6)
  dist
}

pub fn part1(input: String) -> Result(String, Nil) {
  use parsed <- result.map(parse(input))
  list.window_by_2(list.prepend(parsed, 0))
  |> list.map(util.splat(_, dist))
  |> int.sum
  |> int.to_string
}

pub fn part2(input: String) -> Result(String, Nil) {
  use parsed <- result.try(parse(input))
// optimization: transitioning to the same color will always be the greedy-optimal choice.
// so we just need to find the greedy-optimal ordering of the unique colors.
  let counts = util.count(parsed)

  let start = 0
  Ok(int.to_string(part2_loop(start, counts, 0)))
}

fn part2_loop(position: Int, counts: Dict(Int, Int), total: Int) -> Int {
  let next = counts
  |> dict.to_list
  |> list.max(fn(a, b) {
    int.compare(dist(position, a.0), dist(position, b.0))
  })

  case next {
    Error(Nil) -> total
    Ok(#(next_pos, next_count)) -> {
      let new_total = total + 6 * {next_count - 1} + dist(position, next_pos)
      part2_loop(next_pos, dict.delete(counts, next_pos), new_total)
    }
  }
}
