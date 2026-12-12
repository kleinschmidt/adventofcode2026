// import gleam/io
import gleam/result
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/http
import gleam/int
import gleam/io
import gleam/list
// import gleam/result
import gleam/string
import gleam/httpc

import envoy
import filepath
import simplifile

pub fn save(day: Int, year: Int) -> Result(String, String) {
  let input_path = simplifile.current_directory()
  |> result.replace_error("Could not get current directory")
  |> result.map(fn (pwd) {
    ["year", int.to_string(year), "day", int.to_string(day), "input.txt"]
    |> list.fold(pwd, filepath.join)
  })

  let body = create_day_input_request(day, year)
  |> httpc.send()
  |> result.replace_error("Failed to fetch input")
  |> result.try(process_day_input_response)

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

pub fn process_day_input_response(response: Response(String)) -> Result(String, String) {
  case response.status {
    200 -> {
      io.println({
        response.body
        |> string.split("\n")
        |> list.length
        |> int.to_string
        |> fn(lines) {"Received input in body: " <> lines <> " lines"}
      })
      Ok(response.body)
    }
    err -> {
      let body_err = "HTTP Error " <> int.to_string(err) <> ": " <> response.body
      io.print_error(body_err)
      Error(body_err)
    }
  }
}

