import day3

pub fn part1_test() -> Nil {
  let input =
    ".##..
     .##.#
     .....
     #.##.
     ..##."
  assert day3.part1(input) == Ok("2")

  let input =
    "#.#.#
     .....
     #.#.#
     .....
     #.#.#"
  assert day3.part1(input) == Ok("5")
}

pub fn part2_test() -> Nil {
  let input = "
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#"

  assert day3.part2(input) == Ok("5")
}
