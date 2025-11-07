import gleam/int
import gleam/io

pub type Term {
  Variable(Int)
  Lambda(fn(Term) -> Term)
  Apply(Term, Term)
}

pub fn reduce(term: Term) -> Term {
  case term {
    Apply(m, n) -> {
      let n = reduce(n)
      case reduce(m) {
        Lambda(f) -> reduce(f(n))
        m -> Apply(m, n)
      }
    }
    term -> term
  }
}

pub fn to_string(lvl: Int, term: Term) -> String {
  case term {
    Lambda(f) -> "(" <> "λ." <> to_string(lvl + 1, f(Variable(lvl))) <> ")"
    Apply(m, n) -> to_string(lvl, m) <> " " <> to_string(lvl, n)
    Variable(i) -> int.to_string(i)
  }
}

pub fn main() {
  let z =
    Lambda(fn(f) {
      let inner =
        Lambda(fn(x) { Apply(f, Lambda(fn(v) { Apply(Apply(x, x), v) })) })
      Apply(inner, inner)
    })

  io.println(to_string(0, z))
}

