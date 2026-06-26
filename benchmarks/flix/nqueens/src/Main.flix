type alias Solution = List[Int64]

eff Search {
    def pick(size: Int64): Int64
    def fail(): Solution
}

def safe(queen: Int64, diag: Int64, xs: Solution): Bool =
    match xs {
        case Nil => true
        case q :: qs =>
            if (queen != q and queen != q + diag and queen != q - diag)
                safe(queen, diag + 1i64, qs)
            else false
    }

def place(size: Int64, column: Int64): Solution \ Search =
    if (column == 0i64) Nil
    else {
        let rest = place(size, column - 1i64);
        let next = Search.pick(size);
        if (safe(next, 1i64, rest)) next :: rest
        else Search.fail()
    }

def run1(n: Int64): Int64 =
    run {
        let _sol = place(n, n);
        1i64
    } with handler Search {
        def pick(size, resume) = {
            def loop(i, a) =
                if (i == size) a + resume(i)
                else loop(i + 1i64, a + resume(i));
            loop(1i64, 0i64)
        }
        def fail(_, _resume) = 0i64
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(5i64));
    println(run1(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
