// import gleam/io
// 
// import gleam/io
// import gleam/string

import gleam/string
import gleam/int
import gleam/io
import gleam/result

import argv
import filepath
import simplifile.{type FileError}

import input

pub fn main() -> Result(Nil, Nil) {
  case argv.load().arguments {
    ["init", day] -> {
      use day <- result.try(int.parse(day))
      init(day)
    }
    ["input", day] -> {
      use day_int <- result.try(int.parse(day))
      use input <- result.map(input.get(day_int, 2026))
      io.println("Day " <> day <> " input:\n" <> input)
    }
    _ -> Error(usage())
  }
}

fn usage() -> Nil {
io.println_error("usage: gleam run [init $day] [-m dayN]")
}

fn log_fileerror(res: Result(a, FileError)) -> Result(a, Nil) {
  use err <- result.map_error(res)
  io.println_error("FileError: " <> simplifile.describe_error(err))
}

pub fn init(day: Int) -> Result(Nil, Nil) {
  let day = int.to_string(day)

  use cwd <- result.try(log_fileerror(simplifile.current_directory()))
  
  let src_f = cwd
  |> filepath.join("src")
  |> filepath.join("day" <> day <> ".gleam")

  // this is a Result...
  let src_res = src_template
  |> string.trim
  |> string.replace("$DAY", day)
  |> write_if_not_exists(src_f, _)

  let test_f = cwd
  |> filepath.join("test")
  |> filepath.join("day" <> day <> "_test.gleam")

  // also a Result
  let test_res = test_template
  |> string.trim
  // not currently used in template but just in case
  |> string.replace("$DAY", day)
  |> write_if_not_exists(test_f, _)

  [src_res, test_res]
  |> result.all
  |> result.replace(Nil)
  |> log_fileerror
}

fn write_if_not_exists(path: String, contents: String) -> Result(Nil, FileError) {
  simplifile.create_file(path)
  |> result.map_error(fn (err) {
    io.println_error("Cannot write " <> path <> ": " <> simplifile.describe_error(err))
    err
  })
  |> result.try(fn (_) {
    simplifile.write(path, contents)
  })
  |> result.map(fn (_) {
    io.println("Wrote " <> path)
  })
}

pub fn harness(
  day: Int,
  part1: fn(String) -> Result(String, Nil),
  part2: fn(String) -> Result(String, Nil)
) -> Result(Nil, Nil) {
  let day_string = "Day " <> int.to_string(day)
  use input <- result.try(input.get(day, 2026))

  use part1_res <- result.try(part1(input))
  io.println(day_string <> ", part 1: " <> part1_res)

  use part2_res <- result.try(part2(input))
  io.println(day_string <> ", part 2: " <> part2_res)

  Ok(Nil)
}

const src_template = "
// Day $DAY, 2026

import gleam/io
import gleam/result
import gleam/string

import input
import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness($DAY, part1, part2)
}

pub fn part1(input: String) -> Result(String, Nil) {
  Error(Nil)
}

pub fn part2(input: String) -> Result(String, Nil) {
  Error(Nil)
}
"

const test_template = "
import day$DAY

pub fn part1_test() -> Nil {
  assert True
}

pub fn part2_test() -> Nil {
  assert True
}
"
