eff Choose {
    def branch(): Bool
}

enum Tree {
    case Leaf
    case Node(Tree, Int64, Tree)
}

def operator(x: Int64, y: Int64): Int64 =
    Int64.modulo(Int64.abs(x - 503i64 * y + 37i64), 1009i64)

def make(n: Int64): Tree =
    if (n == 0i64) Tree.Leaf
    else {
        let t = make(n - 1i64);
        Tree.Node(t, n, t)
    }

def run1(n: Int64): Int64 =
    region rc {
        let tree = make(n);
        let state = Ref.fresh(rc, 0i64);

        def explore(t) = match t {
            case Tree.Leaf => Ref.get(state)
            case Tree.Node(l, v, r) =>
                let next = if (Choose.branch()) l else r;
                Ref.put(operator(Ref.get(state), v), state);
                operator(v, explore(next))
        };

        def paths() =
            run {
                explore(tree) :: Nil
            } with handler Choose {
                def branch(_, resume) = resume(true) ::: resume(false)
            };

        def loop(i) =
            if (i == 0i64) Ref.get(state)
            else {
                let m = match List.maximum(paths()) {
                    case Some(x) => x
                    case None    => 0i64
                };
                Ref.put(m, state);
                loop(i - 1i64)
            };

        loop(10i64)
    }

def main(): Unit \ IO =
    let n = Sys.Env.runWithIO(() -> argN(5i64));
    println(run1(n))

def argN(d: Int64): Int64 \ Sys.Env.Env =
    List.head(Sys.Env.getArgs()) |> Option.flatMap(Int64.fromString) |> Option.getWithDefault(d)
