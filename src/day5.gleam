// Day 5, 2026

import util
import gleam/bool
import gleam/pair
import gleam/dict.{type Dict}
import gleam/set.{type Set}
import aoc26

import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

import nibble
import nibble/lexer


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

// is this overkill? absolutely.
type Token {
  LBracket
  RBracket
  Num(Int)
  TokMul
  TokDiv
  TokBack
  TokOct
  Arrow
}

fn lexer() {
  lexer.simple([
    lexer.token("[", LBracket),
    lexer.token("]", RBracket),
    lexer.int(Num),
    lexer.token("*", TokMul),
    lexer.token("/", TokDiv),
    lexer.token("bksp", TokBack),
    lexer.token("oct", TokOct),
    lexer.token("->", Arrow),
    lexer.whitespace(Nil) |> lexer.ignore,
  ])
}

// create a parser that emits a single Button
fn parser_button() {
  use _ <- nibble.do(nibble.token(LBracket))
  use toks <- nibble.do(nibble.take_while1("button bits", fn(tok) {tok != RBracket}))
  use _ <- nibble.do(nibble.token(RBracket))
  let button = case toks {
    [Num(n)] -> Ok(Enter(n))
    [TokMul, Num(n)] -> Ok(Mul(n))
    [TokDiv, Num(n)] -> Ok(Div(n))
    [TokBack] -> Ok(Bksp)
    [TokOct] -> Ok(Oct)
    [Num(from), Arrow, Num(to)] -> Ok(Sub(from, to))
    _ -> Error(Nil)
  }

  case button {
    Ok(b) -> nibble.succeed(b)
    Error(_) -> nibble.fail("bad")
  }
}

fn parse(input: String) -> Result(List(Button), Nil) {
  let tokens = input
  |> lexer.run(lexer())
  |> result.map_error(fn (_) {io.println_error("Lexing failed")})
    
  use tokens <- result.try(tokens)

  tokens
  |> nibble.run(nibble.many1(parser_button()))
  |> result.map_error(fn (_) {io.println_error("parsing failed")})
}

// keep a map of how many steps we've taken to reach a node?  or is this not
// necessary??

// do BFS: use a queue of next nodes to check.  for each edge, if it's not in
// the frontier, enqueue it.  (if it is, we know we've visited with at most the
// current depth...)
//
// rather than using an explicit queue can we do it recursively?  whether we
// recursively call traverse 

type Node {
  Node(id: Int)
}

type State {
  State(frontier: List(#(Node, Int)), visited: Set(Node))
}

fn traverse(
  buttons: List(Button),
  stop: fn(Node, Int) -> Bool,
  state: State
) -> State {
  // make this return the state in the base case
  use next <- util.base(list.first(state.frontier), state)

  let assert Ok(rest) = list.rest(state.frontier)
  let #(node, depth) = next
  
  let nexts = {
    // only add more nodes to the frontier when we haven't visited this and
    // we're not too deep.
    use <- bool.guard(
      bool.or(stop(node, depth), set.contains(state.visited, node)),
      list.new()
    )
    // don't bother checking here if we have already visited any of these, we'll
    // toss 'em when they come up if we have in the mean time.  we have to check
    // then anyway in case we've visited them in the mean time anyway.
    list.map(buttons, fn(button) {
      node.id
      |> op(button)
      |> Node
      |> pair.new(depth + 1)
    })
  }

  State(
    list.append(rest, nexts),
    set.insert(state.visited, node)
  )
  |> traverse(buttons, stop, _)
}

// keep track of how deep we've gone; once we hit 3, don't add more

pub fn part1(input: String) -> Result(String, Nil) {
  use buttons <- result.try(parse(input))
  echo buttons
  let state = traverse(
    buttons,
    fn (_, depth) {depth >= 3},
    State(list.wrap(#(Node(0), 0)), set.new())
  )
  echo state.visited
  |> set.to_list
  |> list.map(fn(node) {node.id})
  |> list.sort(int.compare)

  state.visited
  |> set.to_list
  |> list.map(fn (node) {node.id})
  |> int.sum
  |> int.to_string
  |> Ok
}

pub fn part2(input: String) -> Result(String, Nil) {
  let part2_stop = fn (node: Node, _depth: Int) -> Bool {
    let len = node.id
    |> to_digits(10)
    |> list.length
    len > 4
  }

  use buttons <- result.try(parse(input))
  let state = traverse(
    buttons,
    part2_stop,
    State(list.wrap(#(Node(0), 0)), set.new())
  )
  
  let visited = state.visited
  |> set.to_list
  |> list.filter(fn (node) {!part2_stop(node, 0)})
  |> list.map(fn(node) {node.id})
  |> list.sort(int.compare)

  echo visited

  visited
  |> int.sum
  |> int.to_string
  |> Ok
}
