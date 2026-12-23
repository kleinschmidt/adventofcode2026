// Day 3, 2026

import gleam/pair
import gleam/order
import gleam/int
import gleam/dict.{type Dict}
import gleam/list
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
    ys_by_x: Dict(Int, List(Int)),
    xs_by_y: Dict(Int, List(Int))
  )
}

fn has_tree(forest: Forest, tree: Point) -> Bool {
  forest.ys_by_x
  |> dict.get(tree.x)
  |> result.map(fn (ys) {
    list.any(ys, fn (y) {y == tree.y})
  })
  |> result.unwrap(False)
}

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
  let x_idx = dict.upsert(in.ys_by_x, location.x, index(location.y))
  let y_idx = dict.upsert(in.xs_by_y, location.y, index(location.x))

  Forest(trees, x_idx, y_idx)
}

fn parse(input: String) -> Result(Forest, Nil) {
  let init = Forest(list.new(), dict.new(), dict.new())
  parse_loop(string.trim(input), Point(0, 0), init)
}

fn parse_loop(input: String, location: Point, acc: Forest) -> Result(Forest, Nil) {
  case input {
    "."  <> rest -> parse_loop(rest, Point(location.x + 1, location.y), acc)
    "#"  <> rest -> parse_loop(rest, Point(location.x + 1, location.y), tree(acc, location))
    "\n" <> rest -> parse_loop(rest, Point(0, location.y + 1), acc)
    " "  <> rest -> parse_loop(rest, location, acc)
    "" -> Ok(acc)
    _ -> Error(Nil)
  }
}

pub fn part1(input: String) -> Result(String, Nil) {
  use forest <- result.try(parse(input))

  forest.trees
  |> list.map(fn (tree) {
    let assert Ok(xs) = dict.get(forest.xs_by_y, tree.y)
    let assert Ok(ys) = dict.get(forest.ys_by_x, tree.x)

    let xs = list.drop_while(xs, fn(x) {tree.x <= x})
    let ys = list.drop_while(ys, fn(y) {tree.y <= y})

    part1_loop(forest, tree, xs, ys, 0)
  })
  |> int.sum
  |> int.to_string
  |> Ok
}

// use as a `use` to short circuit a base case
fn base(r: Result(a, e), base: b, do: fn(a) -> b) -> b {
  case r {
    Ok(a) -> do(a)
    Error(_) -> base
  }
}

fn part1_loop(
  forest: Forest,
  tree: Point,
  xs: List(Int),
  ys: List(Int),
  acc: Int
) -> Int {

  let nexts = [list.first(xs), list.first(ys)]
  |> result.all()
  |> result.replace_error(acc)

  // instead of result.try, want a fn(Result(nexts, Nil), fn(nexts) -> Int) -> Int
  use nexts <- base(nexts, acc)
  let assert [next_x, next_y] = nexts

  // these are guaranteed positive: xs/ys are sorted and we've dropped elements 
  // that are >= the tree coord.
  let x_edge = tree.x - next_x
  let y_edge = tree.y - next_y

  let #(acc, xs, ys) = case int.compare(x_edge, y_edge) {
    // possible square, see if the other corner is present
    order.Eq -> {
      let acc = case has_tree(forest, Point(tree.x - x_edge, tree.y - y_edge)) {
        True -> {
          acc + 1
        }
        False -> acc
      }
      let assert Ok(xs) = list.rest(xs)
      let assert Ok(ys) = list.rest(ys)
      #(acc, xs, ys)
    }
    // next x is further than next y.  drop y and continue
    order.Gt -> {
      let assert Ok(ys) = list.rest(ys)
      #(acc, xs, ys)
    }
    // next y is further.  drop x and continue
    order.Lt -> {
      let assert Ok(xs) = list.rest(xs)
      #(acc, xs, ys)
    }
  }
  
  part1_loop(forest, tree, xs, ys, acc)
}

// squares can be rotated.  now we need to have a notion of an vector edge.
//
// candidate edges are in quadrant
// next.x <= x
// next.y < y
//
// this is selected so that we can pop off trees from the forest as we go
// (keeping the indices).  the candidates are all earlier in the list of trees
// since it's sorted in reverse order

fn sub(a: Point, b: Point) -> Point {Point(a.x - b.x, a.y - b.y)}
fn add(a: Point, b: Point) -> Point {Point(a.x + b.x, a.y + b.y)}
fn rot(vec: Point) -> Point {Point(vec.y, -vec.x)}

fn is_square(forest: Forest, tree: Point, next: Point) -> Bool {
  // perpendicular vector to the edge between tree and next
  let edge = rot(sub(tree, next))

  [tree, next]
  |> list.map(add(_, edge))
  |> list.all(has_tree(forest, _))
}

// return a pair of points where a.x >= b.x and a.y > b.y, or an error.
fn valid_pair(p: #(Point, Point)) -> Result(#(Point, Point), Nil) {
  let p = case p.0.x >= p.1.x {
    True -> p
    False -> pair.swap(p)
  }
  case p.0.y > p.1.y {
    True -> Ok(p)
    False -> Error(Nil)
  }
}

pub fn part2(input: String) -> Result(String, Nil) {
  use parsed <- result.map(parse(input))

  parsed.trees
  |> list.combination_pairs
  |> list.count(fn (p) {
    valid_pair(p)
    |> result.map(fn(p) {is_square(parsed, p.0, p.1)})
    |> result.unwrap(False)
  })
  |> int.to_string
}
