// Day 4, 2026

// import gleam/io
// import gleam/result
// import gleam/string

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string
import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness(4, part1, part2)
}

fn parse(input: String) -> List(String) {
  input
  |> string.trim
  |> string.split("\n")
}

fn parse_loop(input: String, state: List(Dict(String, Int))) -> List(Dict(String, Int)) {
  
}

fn parse_line(line: String) -> Dict(String, Int) {
  line
}

// we need to find the shortest repeating sequence that's compatible with the
// bits of the pattern that are specified.  the delta between any two _differet_
// colors must _not_ be divisible by the command length.
//
// partition the positions by color.  find the smallest n such that the
// partitions are disjoint, modulo n.

pub fn part1(input: String) -> Result(String, Nil) {
  input
  |> parse
  |> list.length
  |> int.to_string
  |> Ok
}

pub fn part2(_input: String) -> Result(String, Nil) {
  Error(Nil)
}
