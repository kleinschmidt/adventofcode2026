import gleam/result
import gleam/int
import gleam/dict.{type Dict}
import gleam/list
import gleam/option

pub fn count(values: List(a)) -> Dict(a, Int) {
  list.fold(values, dict.new(), fn (acc, i) {
    dict.upsert(acc, i, fn (x) {
      int.add(option.unwrap(x, 0), 1)
    })
  })
}

pub fn splat(args: #(a, b), f: fn(a, b) -> c) -> c {
  f(args.0, args.1)
}

pub type Peel(a) {
  Peel(next: a, rest: List(a))
}

pub fn peel(stuff: List(a)) -> Result(Peel(a), Nil) {
  use next <- result.try(list.first(stuff))
  use rest <- result.try(list.rest(stuff))
  Ok(Peel(next, rest))
}

// use as a `use` to short circuit a base case
pub fn base(r: Result(a, e), base: b, do: fn(a) -> b) -> b {
  case r {
    Ok(a) -> do(a)
    Error(_) -> base
  }
}
