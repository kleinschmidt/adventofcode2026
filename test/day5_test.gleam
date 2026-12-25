import day5

pub fn digits_test() -> Nil {
  assert day5.to_digits(1234, 10) == [4, 3, 2, 1]
  assert day5.from_digits(day5.to_digits(1234, 10), 10) == 1234

  assert day5.to_digits(0, 10) == [0]
  assert day5.from_digits(day5.to_digits(0, 10), 10) == 0

}

pub fn sub_test() -> Nil {
  assert day5.sub(1234, 4, 1) == 1231
  assert day5.op(1234, day5.Sub(4, 1)) == 1231
}

pub fn part1_test() -> Nil {
  assert day5.op(0, day5.Enter(3)) == 3
  assert day5.op(3, day5.Enter(3)) == 33

  assert day5.op(0, day5.Mul(11)) == 0
  assert day5.op(123, day5.Mul(11)) == 1353

  let op = day5.Div(7)
  assert day5.op(118, op) == 16
  assert day5.op(16, op) == 2

  assert day5.op(101, day5.Sub(1, 8)) == 808
  assert day5.op(0, day5.Sub(0, 8)) == 8

  let op = day5.Oct
  assert day5.op(123, op) == 173
  assert day5.op(day5.op(123, op), op) == 255

  let op = day5.Bksp
  assert day5.op(26, op) == 2
  assert day5.op(2, op) == 0
  assert day5.op(0, op) == 0

  assert day5.part1("[9] [*9] [/2] [1->9] [oct] [bksp]") == Ok("4268")

}

pub fn part2_test() -> Nil {
  assert day5.part2("[9] [*9] [/2] [1->9] [oct] [bksp]") == Ok("35332647")
}
