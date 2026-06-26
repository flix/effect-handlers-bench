eff Early {
    def done(i: Int64): Int64
}

def product(xs: List[Int64]): Int64 \ Early =
    match xs {
        case Nil     => 0i64
        case y :: ys => if (y == 0i64) Early.done(0i64) else y * product(ys)
    }

def enumerate(i: Int64): List[Int64] =
    if (i < 0i64) Nil
    else i :: enumerate(i - 1i64)

def runProduct(xs: List[Int64]): Int64 =
    run {
        product(xs)
    } with handler Early {
        def done(r, _resume) = r
    }

def prodLoop(i: Int64, a: Int64, xs: List[Int64]): Int64 =
    if (i == 0i64) a
    else prodLoop(i - 1i64, a + runProduct(xs), xs)

def runProductEarly(n: Int64): Int64 =
    prodLoop(n, 0i64, enumerate(1000i64))

def argN(default: Int64): Int64 \ Sys.Env.Env =
    match List.head(Sys.Env.getArgs()) {
        case Some(s) => match Int64.fromString(s) {
            case Some(v) => v
            case None    => default
        }
        case None => default
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(5i64));
    println(runProductEarly(n))
