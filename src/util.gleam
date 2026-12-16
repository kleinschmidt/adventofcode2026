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
