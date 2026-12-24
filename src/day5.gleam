// Day 5, 2026

import gleam/list
import gleam/string
import gleam/int
import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness(5, part1, part2)
}


pub fn to_digits(x: Int, base: Int) -> List(Int) {
  assert x >= 0
  assert base > 0
  let rest = x / base
  let this = x % base
  case rest > 0 {
    // low place first
    True -> [this, ..to_digits(rest, base)]
    False -> list.wrap(this)
  }
}

pub fn from_digits(digits: List(Int), base: Int) -> Int {
  // digits are low-first, want to process high first.
  list.fold_right(digits, from: 0, with: fn(acc, digit) {acc * base + digit})
}

pub fn sub(n: Int, from: Int, to: Int) -> Int {
  n
  |> to_digits(10)
  |> list.map(fn (x) {
    case x == from {
      True -> to
      False -> x
    }
  })
  |> from_digits(10)
}

pub type Button {
  Enter(Int)
  Mul(Int)
  Div(Int)
  Sub(Int,Int)
  Oct
  Bksp
}

pub fn op(in: Int, button: Button) -> Int {
  case button {
    Enter(n) -> in * 10 + n
    Mul(n) -> in * n
    Div(n) -> in / n
    Sub(from, to) -> sub(in, from, to)
    Oct -> {
      in
      |> to_digits(8)
      |> from_digits(10)
    }
    Bksp -> {
      in
      |> to_digits(10)
      // drop least significant digits
      |> list.drop(1)
      |> from_digits(10)
    }
  }
}

pub fn part1(_input: String) -> Result(String, Nil) {
  Error(Nil)
}

pub fn part2(_input: String) -> Result(String, Nil) {
  Error(Nil)
}
