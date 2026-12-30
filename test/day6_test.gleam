import day6

const test_input = "
  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
"

pub fn part1_test() -> Nil {
  assert day6.part1(test_input) == Ok("6")
}

pub fn part2_test() -> Nil {
  Nil
}
