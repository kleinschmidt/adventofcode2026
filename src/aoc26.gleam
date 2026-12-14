// import gleam/io
// 
// import gleam/io
// import gleam/string

import gleam/set
import gleam/string
import gleam/int
import gleam/io
import gleam/list
import gleam/result

import argv
import filepath
import simplifile.{type FileError}

pub fn main() -> Result(Nil, Nil) {
  case argv.load().arguments {
    ["init", day] -> {
      use day <- result.try(int.parse(day))
      init(day)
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

const src_template = "
// Day $DAY, 2026

import gleam/io
import gleam/result
import gleam/string

import input

pub fn main() -> Result(Nil, Nil) {
  use input <- result.map(input.get($DAY, 2026))

  part1(input)
  |> string.append(\"Day $DAY, part 1:\\n\", _)
  |> io.println

  part2(input)
  |> string.append(\"Day $DAY, part 2:\\n\", _)
  |> io.println
}

pub fn part1(input: String) -> String {
  todo
}

pub fn part2(input: String) -> String {
  todo
}
"

const test_template = "
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn part1_test() -> Nil {
  todo
}

pub fn part2_test() -> Nil {
  todo
}
"
