// Day 3, 2026

import gleam/dict.{type Dict}
import gleam/list
import gleam/io
import gleam/option.{type Option}
import gleam/result
import gleam/string

import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness(3, part1, part2)  
}

// we are finding squares.
//
// 1. find the coordinates of all the hash marks (trees)
// 2. find potential edges: trees that share an x or y coordinate, and record
//    disance between them.
//
//    or, just make row/col indices (x -> [ys...] adn y -> [xs...])
// 3. start from top left (only move right/down allowed)

type Point {
  Point(x: Int, y: Int)
}

type Forest {
  Forest(
    trees: List(Point),
    x_index: Dict(Int, List(Point)),
    y_index: Dict(Int, List(Point))
  )
}

// fn push_or_init(

fn index(new: a) -> fn(Option(List(a))) -> List(a) {
  fn (idx: Option(List(a))) {
    case idx {
      option.Some(idx) -> [new, ..idx]
      option.None -> list.wrap(new)
    }
  }
}

fn tree(in: Forest, location: Point) -> Forest {
  let trees = [location, ..in.trees]
  let xs = dict.upsert(in.x_index, location.x, index(location))
  let ys = dict.upsert(in.y_index, location.y, index(location))

  Forest(trees, xs, ys)
}

fn parse(input: String) -> Result(Forest, Nil) {
  let init = Forest(list.new(), dict.new(), dict.new())
  parse_loop(input, Point(0, 0), init)
}

fn parse_loop(input: String, location: Point, acc: Forest) -> Result(Forest, Nil) {
  case input {
    "."  <> rest -> parse_loop(rest, Point(location.x + 1, location.y), acc)
    "#"  <> rest -> parse_loop(rest, Point(location.x + 1, location.y), tree(acc, location))
    "\n" <> rest -> parse_loop(rest, Point(0, location.y + 1), acc)
    "" -> Ok(acc)
    _ -> Error(Nil)
  }
}

pub fn part1(input: String) -> Result(String, Nil) {
  use points <- result.try(parse(input))
  echo points
  Error(Nil)
}

pub fn part2(input: String) -> Result(String, Nil) {
  Error(Nil)
}
