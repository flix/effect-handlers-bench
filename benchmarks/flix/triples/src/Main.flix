eff Flip {
    def flip(): Bool
}

eff Fail {
    def fail(): Int64
}

def choice(n: Int64): Int64 \ {Flip, Fail} =
    if (n < 1i64) Fail.fail()
    else if (Flip.flip()) n
    else choice(n - 1i64)

def hash(a: Int64, b: Int64, c: Int64): Int64 =
    Int64.modulo(53i64 * a + 2809i64 * b + 148877i64 * c, 1000000007i64)

def triple(n: Int64, s: Int64): Int64 \ {Flip, Fail} =
    let i = choice(n);
    let j = choice(i - 1i64);
    let k = choice(j - 1i64);
    if (i + j + k == s) hash(i, j, k)
    else Fail.fail()

def runTriples(n: Int64, s: Int64): Int64 =
    run {
        triple(n, s)
    } with handler Fail {
        def fail(_, _resume) = 0i64
    } with handler Flip {
        def flip(_, resume) = Int64.modulo(resume(true) + resume(false), 1000000007i64)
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
    let n = Sys.Env.runWithIO(() -> argN(10i64));
    println(runTriples(n, n))
