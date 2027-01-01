// Day 6, 2026

import gleam/string
import util
import gleam/bool
import gleam/order
import gleam/int
import gleam/pair
import gleam/set.{type Set}
import gleam/list
import gleam/dict.{type Dict}
import gleam/io
import gleam/result
import gleam/option.{type Option}
import nibble
import nibble/lexer

import aoc26

pub fn main() -> Result(Nil, Nil) {
  aoc26.harness(6, part1, part2)
}

type Token {
  Dash
  Num(Int)
  Comma
}

fn parse(input: String) -> Result(List(#(Int, List(Int))), Nil) {

  let lexer = {
    lexer.simple([
      lexer.token("-", Dash),
      lexer.token(",", Comma),
      lexer.int(Num),
      lexer.whitespace(Nil) |> lexer.ignore
    ])
  }

  let take_number = {
    use tok <- nibble.take_map("Expected number")
    case tok {
      Num(n) -> option.Some(n)
      _ -> option.None
    }
  }

  let parser = {
    use left <- nibble.do(take_number)
    use _ <- nibble.do(nibble.token(Dash))
    use rights <- nibble.do(nibble.sequence(take_number, nibble.token(Comma)))

    nibble.return(#(left, rights))
  }
  |> nibble.many

  input
  |> lexer.run(lexer)
  |> result.map_error(fn (_) {io.println_error("lexing failed")})
  |> result.try(fn (tokens) {
    tokens
    |> nibble.run(parser)
    |> result.map_error(fn (_) {io.println_error("parsing failed")})
  })
}

type Graph {
  Graph(nodes: Set(Int), edges: Dict(Int, Set(Int)))
}

fn insert_edge(g: Graph, edge: #(Int, Int)) -> Graph {
  let #(from, to) = edge
  let nodes = g.nodes
  |> set.insert(from)
  |> set.insert(to)

  let edges = g.edges
  |> dict.upsert(from, fn(targets: Option(Set(Int))) {
    targets
    |> option.unwrap(set.new())
    |> set.insert(to)
  })

  Graph(nodes, edges)
}

// have a feeling that the direction is meaningful...
fn symmetrize_edges(g: Graph) -> Graph {
  g.edges
  |> dict.to_list
  |> list.flat_map(fn (edge) {
    let #(from, tos) = edge
    tos
    |> set.to_list
    |> list.map(pair.new(_, from))
  })
  |> list.fold(g, insert_edge)
}

fn degree(g: Graph, n: Int) -> Result(Int, Nil) {
  dict.get(g.edges, n)
  |> result.map(set.size)
}

// start from a corner.
//
// only place new nodes "to the right of" (+x) or "below" (+y) an already placed
// node.
//
// candidates for placement are unplaced nodes reachable from already placed
// nodes.
//
// pick the least ambiguous node to place.
//
// okay so totally greedy approach doesn't work here.  or at least the "least
// ambiguous" heuristic isn't right.  I think what's missing is that we need to
// know that we're not missing a constraint because we don't do "back edges" (up
// or left).  so we additionally need to know that both the x-1 and y-1 have been placed.  and I think that with that constraint, we don't need to worry about "ambiguity"...

type Point {
  Point(x: Int, y: Int)
}

fn add(a: Point, b: Point) -> Point {Point(a.x + b.x, a.y + b.y)}
fn norm(p: Point) -> Int {p.x + p.y}

type State {
  State(
    graph: Graph,
    placed: Dict(Int, Point),
    frontier: Dict(Int, Set(Point))
  )
}

fn point_to_string(p: Point) -> String {
  "(" <> int.to_string(p.x) <> ", " <> int.to_string(p.y) <> ")"
}

fn pair_to_string(p: #(Int, Set(Point))) -> String {
  let #(id, points) = p

  let points_string = points
  |> set.to_list
  |> list.map(point_to_string)
  |> string.join(", ")

  int.to_string(id) <> " => [" <> points_string <> "]"
}

fn frontier_to_string(state: State) -> String {
  state.frontier
  |> dict.to_list
  |> list.map(pair_to_string)
  |> string.join("\n  ")
}

fn update(state: State, node: Int, location: Point) -> State {
  let placed = state.placed
  |> dict.insert(node, location)

// add the downstream nodes from this one to the frontier.
  let frontier = state.frontier
  |> dict.delete(node)
  |> dict.map_values(fn (_, next) {
    set.delete(next, location)
  })
  |> dict.combine({
    let assert Ok(nexts) = dict.get(state.graph.edges, node)

    {
      io.print("connections: ")
      nexts
      |> set.to_list
      |> list.map(int.to_string)
      |> string.join(", ")
      |> io.println
    }

    nexts
    |> set.filter(fn (next) {
      !dict.has_key(placed, next)
    })
    |> set.to_list
    |> list.map(fn (next) {
      #(next,
        set.from_list([
          add(location, Point(1, 0)),
          add(location, Point(0, 1)),
        ])
      )
    })
    |> dict.from_list
  }, with: set.intersection)

  State(state.graph, placed, frontier)
}

// a node is placeable if two neighbors are placed _or_ one neighbor is placed
// and either x or y is 0
//
// 4 edges: 2+ neighbors placed (<=2 un-placed), no neighbors w/ 0s
// 3 edges: 1+ neighbor placed (<=2 un-placed), one neighbor w/ 0
// 2 edges: 1+ neighbor placed (<=1 un-placed), two neighbors w/ 0s
//
// n_zeros = 4 - n_edges
// 
//
// find the first node + position where there are at most 2 edges that are _not_
// placed...

fn score(state: State, node: #(Int, Set(Point))) -> Int {
  let #(id, _) = node
  let assert Ok(neighbors) = dict.get(state.graph.edges, id)
  let n_placed_neighbors = neighbors
  |> set.to_list
  |> list.count(dict.has_key(state.placed, _))

  
}

fn pick_next(state: State) -> Result(#(Int, Point), Nil) {
  io.println("frontier:\n  " <> frontier_to_string(state))
  use next <- result.try({
    state.frontier
    |> dict.to_list
    |> list.flat_map(fn (p) {
      let #(id, points) = p
      points
      |> set.to_list
      |> list.map(pair.new(id, _))
    })
    |> list.
    |> list.max(fn (a, b) {
      int.compare(set.size(b.1), set.size(a.1))
    })
  })

  use location <- result.map({
    let locations = pair.second(next)
    locations
    |> set.to_list
    |> list.first
  })

  io.println("next: " <> pair_to_string(next) <> " -> " <> point_to_string(location))

  #(next.0, location)
}

fn midpoint(state: State) -> Result(Int, Nil) {
  use max <- result.try({
    state.placed
    |> dict.values
    |> list.max(fn (a, b) {int.compare(norm(a), norm(b))})
  })

  let mid = Point(max.x / 2, max.y / 2)
  state.placed
  |> dict.filter(fn (_, loc) {loc == mid})
  |> dict.keys
  |> list.first
}

fn part1_loop(state: State) -> State {
  use next <- util.base(pick_next(state), state)
  let next_state = update(state, next.0, next.1)
  part1_loop(next_state)
}

pub fn part1(input: String) -> Result(String, Nil) {
  use edges <- result.try(parse(input))

  let graph = edges
  |> list.flat_map(fn (edge) {
    let #(from, tos) = edge
    list.map(tos, pair.new(from, _))
  })
  |> list.fold(Graph(set.new(), dict.new()), insert_edge)
  |> symmetrize_edges

  use degrees <- result.try({
    graph.nodes
    |> set.to_list
    |> list.map(fn (node) {
      use deg <- result.map(degree(graph, node))
      #(node, deg)
    })
    |> result.all
  })

  use start <- result.try({
    degrees
    |> list.max(fn (a, b) {
      order.reverse(int.compare)(a.1, b.1)
    })
    |> result.map(pair.first)
  })

  io.println("init: " <> pair_to_string(#(start, set.from_list(list.wrap(Point(0, 0))))))
  
  let state = State(graph, dict.new(), dict.new())
  |> update(start, Point(0, 0))
  |> part1_loop

  // echo state.placed

  state
  |> midpoint
  |> result.map(int.to_string)
}

pub fn part2(_input: String) -> Result(String, Nil) {
  Error(Nil)
}
