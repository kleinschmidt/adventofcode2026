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
import directories
import filepath
import simplifile

pub fn get(day: Int, year: Int) -> Result(String, Nil) {
  use cache <- result.try(cache_file(day, year))
  // Error means cache doesn't exist/not readable, so fetch + save
  use _ <- result.try_recover(simplifile.read(cache))
  use fetched <- result.map(fetch(day, year))
  // save in cache.  if this fails we still want to return the fetched value.
  let _ = save(fetched, day, year)
  fetched
}

fn fetch(day: Int, year: Int) -> Result(String, Nil) {
  create_day_input_request(day, year)
  |> httpc.send()
  |> result.replace_error(Nil)
  |> result.try(process_day_input_response)
}

fn save(body: String, day: Int, year: Int) -> Result(Nil, Nil) {
  use cache <- result.try(cache_file(day, year))
  io.println("cache file: " <> cache)
  use err <- result.map_error(simplifile.write(cache, body))
  io.println_error("Failed to save cache: " <> simplifile.describe_error(err) <> "\n")
}

// returns cache root, creating if needed
fn cache_file(day: Int, year: Int) -> Result(String, Nil) {
  use cache_root <- result.try(directories.cache_dir())

  let cache_dir = [
    "aoc", "year", int.to_string(year), "day", int.to_string(day)
  ]
  |> list.fold(cache_root, filepath.join)

  try_create_all(cache_dir)
  |> result.map(filepath.join(_, "input.txt"))
}

fn try_create_all(dir: String) -> Result(String, Nil) {
  simplifile.create_directory_all(dir)
  |> result.replace(dir)
  |> result.map_error(fn (err) {
    io.println_error(
      "Failed to create direcotry " <> dir <> ": "
        <> simplifile.describe_error(err) <> "\n"
    )
  })
}

pub fn create_day_input_request(day: Int, year: Int) -> Request(String) {
  let req = request.new()
  |> request.set_method(http.Get)
  |> request.set_host("adventofcode.com")
  |> request.set_path({
    [int.to_string(year), "day", int.to_string(day), "input"]
    |> string.join("/")
  })

  case envoy.get("AOC_SESSION_COOKIE") {
    Ok(session) -> request.set_cookie(req, "session", session)
    Error(Nil) -> req
  }
}

pub fn process_day_input_response(response: Response(String)) -> Result(String, Nil) {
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
      io.println_error(body_err <> "\n")
      Error(Nil)
    }
  }
}

