import gleeunit
import gleeunit/should
import lambdacalculus as lamcalc

pub fn main() {
  gleeunit.main()
}

pub fn variable_reduction_test() {
  let term = lamcalc.Variable(0)
  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(0))

  let term2 = lamcalc.Variable(42)
  lamcalc.reduce(term2)
  |> should.equal(lamcalc.Variable(42))
}

pub fn identity_function_test() {
  // (λx.x) a → a
  let id = lamcalc.Lambda(fn(x) { x })
  let a = lamcalc.Variable(42)
  let term = lamcalc.Apply(id, a)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(42))
}

pub fn k_combinator_test() {
  // K = λx.λy.x
  // K a b → a
  let k = lamcalc.Lambda(fn(x) { lamcalc.Lambda(fn(y) { x }) })
  let a = lamcalc.Variable(10)
  let b = lamcalc.Variable(20)
  let term = lamcalc.Apply(lamcalc.Apply(k, a), b)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(10))
}

pub fn multiple_application_test() {
  // (λx.x) (λy.y) a → a
  let id = lamcalc.Lambda(fn(x) { x })
  let inner_id = lamcalc.Lambda(fn(y) { y })
  let a = lamcalc.Variable(99)
  let term = lamcalc.Apply(lamcalc.Apply(id, inner_id), a)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(99))
}

pub fn double_application_test() {
  // (λf.λx.f (f x)) (λy.y) z → z
  let double_apply =
    lamcalc.Lambda(fn(f) {
      lamcalc.Lambda(fn(x) { lamcalc.Apply(f, lamcalc.Apply(f, x)) })
    })
  let id = lamcalc.Lambda(fn(y) { y })
  let z = lamcalc.Variable(7)
  let term = lamcalc.Apply(lamcalc.Apply(double_apply, id), z)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(7))
}

pub fn normalization_test() {
  // (λx.x) ((λy.y) z) → z
  let id = lamcalc.Lambda(fn(x) { x })
  let inner_id = lamcalc.Lambda(fn(y) { y })
  let z = lamcalc.Variable(3)
  let term = lamcalc.Apply(id, lamcalc.Apply(inner_id, z))

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(3))
}

pub fn to_string_variable_test() {
  lamcalc.to_string(0, lamcalc.Variable(5))
  |> should.equal("5")

  lamcalc.to_string(10, lamcalc.Variable(0))
  |> should.equal("0")
}

pub fn to_string_application_test() {
  let term = lamcalc.Apply(lamcalc.Variable(1), lamcalc.Variable(2))
  lamcalc.to_string(0, term)
  |> should.equal("1 2")
}

pub fn complex_expression_test() {
  // (λx.λy.x y) (λz.z) w → w
  let apply_func =
    lamcalc.Lambda(fn(x) { lamcalc.Lambda(fn(y) { lamcalc.Apply(x, y) }) })
  let id = lamcalc.Lambda(fn(z) { z })
  let w = lamcalc.Variable(8)
  let term = lamcalc.Apply(lamcalc.Apply(apply_func, id), w)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(8))
}

pub fn church_encoding_test() {
  let church_true = lamcalc.Lambda(fn(x) { lamcalc.Lambda(fn(y) { x }) })
  let a = lamcalc.Variable(1)
  let b = lamcalc.Variable(2)
  let term = lamcalc.Apply(lamcalc.Apply(church_true, a), b)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Variable(1))
}

pub fn multiple_reductions_test() {
  let id = lamcalc.Lambda(fn(x) { x })
  let term = lamcalc.Apply(id, lamcalc.Apply(id, lamcalc.Variable(5)))

  let once_reduced = lamcalc.reduce(term)
  let twice_reduced = lamcalc.reduce(once_reduced)

  twice_reduced
  |> should.equal(lamcalc.Variable(5))
}

pub fn apply_non_lambda_test() {
  let x = lamcalc.Variable(1)
  let y = lamcalc.Variable(2)
  let term = lamcalc.Apply(x, y)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Apply(lamcalc.Variable(1), lamcalc.Variable(2)))
}

pub fn deep_nested_reduction_test() {
  // (λx.λy.x y y) (λz.z) a → a a
  let func =
    lamcalc.Lambda(fn(x) {
      lamcalc.Lambda(fn(y) { lamcalc.Apply(lamcalc.Apply(x, y), y) })
    })
  let id = lamcalc.Lambda(fn(z) { z })
  let a = lamcalc.Variable(5)
  let term = lamcalc.Apply(lamcalc.Apply(func, id), a)

  lamcalc.reduce(term)
  |> should.equal(lamcalc.Apply(lamcalc.Variable(5), lamcalc.Variable(5)))
}
