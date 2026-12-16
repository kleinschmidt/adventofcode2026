import day2

pub fn part1_test() -> Nil {
  assert day2.part1("obbvb") == Ok("16")
  assert day2.part1("roygbv") == Ok("11")
  assert day2.part1("vbgyor") == Ok("30")
  assert day2.part1("vvvvvv") == Ok("35")
}

pub fn part2_test() -> Nil {
  assert day2.part2("rybryb") == Ok("32")
  assert day2.part2("vrvbvg") == Ok("33")
  assert day2.part2("groovyyoyo") == Ok("55")
  assert day2.part2("roygbvroygbvroygbv") == Ok("103")
}
