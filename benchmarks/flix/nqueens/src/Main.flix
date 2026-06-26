eff Search {
    def pick(size: Int64): Int64
    def fail(): List[Int64]
}

def safe(queen: Int64, diag: Int64, xs: List[Int64]): Bool =
    match xs {
        case Nil => true
        case q :: qs =>
            if (queen != q and queen != q + diag and queen != q - diag)
                safe(queen, diag + 1i64, qs)
            else false
    }

def place(size: Int64, column: Int64): List[Int64] \ Search =
    if (column == 0i64) Nil
    else {
        let rest = place(size, column - 1i64);
        let next = Search.pick(size);
        if (safe(next, 1i64, rest)) next :: rest
        else Search.fail()
    }

def pickLoop(i: Int64, a: Int64, size: Int64, resume: Int64 -> Int64 \ ef): Int64 \ ef =
    if (i == size) a + resume(i)
    else pickLoop(i + 1i64, a + resume(i), size, resume)

def runQueens(n: Int64): Int64 =
    run {
        let _sol = place(n, n);
        1i64
    } with handler Search {
        def pick(size, resume) = pickLoop(1i64, 0i64, size, resume)
        def fail(_, _resume) = 0i64
    }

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
    println(runQueens(n))
