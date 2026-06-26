eff Operator {
    def operator(x: Int64): Unit
}

def oloop(i: Int64, s: Int64): Int64 \ Operator =
    if (i == 0i64) s
    else {
        Operator.operator(i);
        oloop(i - 1i64, s)
    }

def runOp(n: Int64, s: Int64): Int64 =
    run {
        oloop(n, s)
    } with handler Operator {
        def operator(x, resume) =
            let y = resume();
            Int64.modulo(Int64.abs(x - 503i64 * y + 37i64), 1009i64)
    }

def step(l: Int64, s: Int64, n: Int64): Int64 =
    if (l == 0i64) s
    else step(l - 1i64, runOp(n, s), n)

def runResumeNontail(n: Int64): Int64 =
    step(1000i64, 0i64, n)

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
    println(runResumeNontail(n))
