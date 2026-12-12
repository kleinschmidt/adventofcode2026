// import gleam/io
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/http
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import gleam/httpc

import envoy
import argv
import input

pub fn main() -> Nil {
  case argv.load().arguments {
    ["input", day] -> {
      day
      |> int.parse
      |> result.map(input.save(_, 2026))
      |> result.unwrap(Nil)
    }
    _ -> io.print_error("usage: gleam run input $day")
  }

  let req = create_day_input_request(1, 2026)
  let resp = httpc.send(req)

  case resp {
    Ok(r) -> process_day_input_response(r)
    Error(_) -> {
      io.print_error("Error in httpc.send")
    }
  }
}

pub fn create_day_input_request(day: Int, year: Int) -> Request(String) {
  request.new()
  |> request.set_method(http.Get)
  |> request.set_host("adventofcode.com")
  |> request.set_path({
    [int.to_string(year), "day", int.to_string(day), "input"]
    |> string.join("/")
  })
  |> fn(req) {
    case envoy.get("AOC_SESSION_COOKIE") {
      Ok(session) -> request.set_cookie(req, "session", session)
      Error(Nil) -> req
    }
  }
}

pub fn process_day_input_response(response: Response(String)) -> Nil {
  case response.status {
    200 -> io.println({
      response.body
      |> string.split("\n")
      |> list.length
      |> int.to_string
      |> fn(lines) {"Received input in body: " <> lines <> " lines"}
    })
    err -> io.print_error("HTTP Error " <> int.to_string(err) <> ": " <> response.body)
  }
}
