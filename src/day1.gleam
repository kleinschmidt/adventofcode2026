// Day 1, 2026

import gleam/option
import gleam/dict.{type Dict}
import gleam/list
import gleam/int
import gleam/io
import gleam/order.{type Order}
import gleam/pair
import gleam/result
import gleam/string

import input

pub fn main() -> Result(Nil, Nil) {
  use input <- result.map(input.get(1, 2026))

  part1(input)
  |> string.append("Day 1, part 1:\n", _)
  |> io.println

  part2(input)
  |> string.append("Day 1, part 2:\n", _)
  |> io.println
}

fn parse(input: String) -> List(Int) {
  let result = input
  |> string.trim
  |> string.split("\n")
  |> list.map(int.parse)
  |> result.all

  let assert Ok(ints) = result
  ints
}

pub fn part1(input: String) -> String {
  input
  |> parse
  |> count
  |> dict.to_list
  |> top_n(pair_compare, 3)
  |> list.map(pair.first)
  |> int.product
  |> int.to_string
}

fn top_n(values: List(a), by: fn(a, a) -> Order, n: Int) -> List(a) {
  values
  |> list.fold(list.new(), fn (topn, value) {
    topn
    |> list.prepend(value)
    |> list.sort(by: fn (a, b) {
      // we want the _top_ n; reverse order puts highest first
      order.negate(by(a, b))
    })
    |> list.take(n)
  })
}

fn pair_compare(a: #(Int, Int), b: #(Int, Int)) -> Order {
  int.compare(pair.second(a), pair.second(b))
}

fn count(values: List(a)) -> Dict(a, Int) {
  list.fold(values, dict.new(), fn (acc, i) {
    dict.upsert(acc, i, fn (x) {
      int.add(option.unwrap(x, 0), 1)
    })
  })
}

pub fn part2(input: String) -> String {
  input
  |> parse
  |> count
  |> dict.to_list
  |> top_n(fn (a, b) {
    order.negate(pair_compare(a, b))
  }, 3)
  |> list.map(pair.first)
  |> int.product
  |> int.to_string
}
