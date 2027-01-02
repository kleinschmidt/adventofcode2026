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

fn parse(input: String) -> Result(Graph, Nil) {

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

  use edges <- result.map({
    input
    |> lexer.run(lexer)
    |> result.map_error(fn (_) {io.println_error("lexing failed")})
    |> result.try(fn (tokens) {
      tokens
      |> nibble.run(parser)
      |> result.map_error(fn (_) {io.println_error("parsing failed")})
    })
  })

  edges
  |> list.flat_map(fn (edge) {
    let #(from, tos) = edge
    list.map(tos, pair.new(from, _))
  })
  |> list.fold(Graph(set.new(), dict.new()), insert_edge)
  |> symmetrize_edges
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

    // {
    //   io.print("connections: ")
    //   nexts
    //   |> set.to_list
    //   |> list.map(int.to_string)
    //   |> string.join(", ")
    //   |> io.println
    // }

    let next_locations = case location, set.size(nexts) {
      Point(0, 0), 2 -> [Point(0, 1), Point(1, 0)]
      Point(0, _), 2 -> [Point(1, 0)]
      Point(_, 0), 2 -> [Point(0, 1)]
      _, _ -> [Point(0, 1), Point(1, 0)]
    }
    |> list.map(add(location, _))
    |> set.from_list

    nexts
    |> set.filter(fn (next) {
      !dict.has_key(placed, next)
    })
    |> set.to_list
    |> list.map(fn (next) {
      #(next, next_locations)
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
// how about "number of constraints satisfied >= 2"?  the tricky thing is that
// zeros are only constraints if there's <4 edges...and not _every_ missing edge
// is going to be a 0 (bottom/right edges).  but we really only care about
// _incoming_ edges as constraints, since we only ever have outgoing edges
// generating constraints.  so what we care about is whether the spot above
// (y-1, x) and to the left (x-1, y) are occupied _or_ (if edges <4) out of
// bounds.
//
// we need also to consider boundary conditions when generating candidates...
// although maybe we can handle that by considering ambiguity??
//
// I can't get away from the feeling that there's something more generic that
// I'm missing ........
fn pick_next(state: State) -> Result(#(Int, Point), Nil) {
  // io.println("frontier:\n  " <> frontier_to_string(state))
  use next <- result.map({
    state.frontier
    |> dict.to_list
    |> list.flat_map(fn (p) {
      let #(id, points) = p
      points
      |> set.to_list
      |> list.map(pair.new(id, _))
    })
    |> list.find(fn (p) {
      let #(id, point) = p
      let assert Ok(neighbors) = dict.get(state.graph.edges, id)
      let n_placed = neighbors
      |> set.to_list
      |> list.count(dict.has_key(state.placed, _))

      // to be a boundary, need _both_ <4 edges _and_ a zero coord (we don't
      // include other edges)
      let boundary_count = case point, set.size(neighbors) < 4 {
        Point(0, _), True -> 1
        Point(_, 0), True -> 1
        _, _ -> 0
      }

      n_placed + boundary_count >= 2
    })
  })

  let #(id, location) = next
  // io.println("next: " <> int.to_string(id) <> " -> " <> point_to_string(location))

  next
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

// fn graph_init(edges: 

fn solve(graph: Graph) -> Result(State, Nil) {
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

  // io.println("init: " <> pair_to_string(#(start, set.from_list(list.wrap(Point(0, 0))))))
  
  State(graph, dict.new(), dict.new())
  |> update(start, Point(0, 0))
  |> solve_loop
  |> Ok
}

fn solve_loop(state: State) -> State {
  use next <- util.base(pick_next(state), state)
  let next_state = update(state, next.0, next.1)
  solve_loop(next_state)
}

pub fn part1(input: String) -> Result(String, Nil) {
  use graph <- result.try(parse(input))
  use state <- result.try(solve(graph))

  state
  |> midpoint
  |> result.map(int.to_string)
}

pub fn part2(_input: String) -> Result(String, Nil) {
  Error(Nil)
}
