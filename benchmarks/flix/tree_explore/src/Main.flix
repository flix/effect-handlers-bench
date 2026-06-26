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

def explore(t: Tree, st: Ref[Int64, r]): Int64 \ {Choose, r} =
    match t {
        case Tree.Leaf => Ref.get(st)
        case Tree.Node(l, v, rt) =>
            let nxt = if (Choose.branch()) l else rt;
            Ref.put(operator(Ref.get(st), v), st);
            operator(v, explore(nxt, st))
    }

def paths(tree: Tree, st: Ref[Int64, r]): List[Int64] \ r =
    run {
        explore(tree, st) :: Nil
    } with handler Choose {
        def branch(_, resume) = resume(true) ::: resume(false)
    }

def teLoop(i: Int64, tree: Tree, st: Ref[Int64, r]): Int64 \ r =
    if (i == 0i64) Ref.get(st)
    else {
        let m = match List.maximum(paths(tree, st)) {
            case Some(x) => x
            case None    => 0i64
        };
        Ref.put(m, st);
        teLoop(i - 1i64, tree, st)
    }

def runTreeExplore(n: Int64): Int64 =
    region rc {
        let st = Ref.fresh(rc, 0i64);
        teLoop(10i64, make(n), st)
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
    println(runTreeExplore(n))
