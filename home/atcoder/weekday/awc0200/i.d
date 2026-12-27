void main() { runSolver(); }

void problem() {
  auto N = scan!int;
  auto M = scan!int;
  auto K = scan!int;
  auto G = scan!long;
  auto S = scan!int;
  auto T = scan!int;
  auto PQ = scan!long(2 * N).chunks(2).array;
  auto E = scan!long(7 * M).chunks(7).array;
  enum INF = long.max / 3;

  auto solve() {
    auto graph = new int[][](N, 0);
    foreach(i, e; E.enumerate(0)) {
      e[0]--; e[1]--;
      graph[e[0]] ~= i;
    }

    long ans = INF;
    foreach(u; 0..K + 1) foreach(v; u + 1..K + 2) {
      if (!(u <= S && S < v && u <= T && T < v)) continue;

      auto cost = new long[][](N, K + 1);
      foreach(ref c; cost) c[] = INF;
      cost[0][S] = G * (v - u - 1);

      for(auto queue = [[0L, S, cost[0][S]]].heapify!"a[2] > b[2]"; !queue.empty; ) {
        auto cur = queue.front;
        queue.removeFront();

        auto node = cur[0];
        auto height = cur[1];
        auto cc = cur[2];
        if (cc != cost[node][height]) continue;

        foreach(h; u..v) {
          long hc = abs(h - height) * (PQ[node][h > cur[1] ? 0 : 1]);
          if (cost[node][h].chmin(cc + hc)) {
            queue.insert([node, h, cost[node][h]]);
          }
        }

        foreach(next; graph[node]) {
          auto edge = E[next];
          if (height < edge[2] || edge[3] < height) continue;

          auto nextNode = edge[1];
          long nc = edge[4] + edge[6] * abs(height - edge[5]);
          if (cost[nextNode][height].chmin(cc + nc)) {
            queue.insert([nextNode, height, cost[nextNode][height]]);
          }
        }
      }

      // [u, v, cost[0][S]].deb;
      // cost.each!deb;
      ans = min(ans, cost.back[T]);
    }

    return ans == INF ? "NA" : ans.to!string;
  }

  outputForAtCoder(&solve);
}

// ----------------------------------------------

import std;
string scan(){ static string[] ss; while(!ss.length) ss = readln.chomp.split; string res = ss[0]; ss.popFront; return res; }
T scan(T)(){ return scan.to!T; }
T[] scan(T)(long n){ return n.iota.map!(i => scan!T()).array; }
T[] compress(T)(T[] arr, T origin = T.init) { T[T] indecies; arr.dup.sort.uniq.enumerate(origin).each!((i, t) => indecies[t] = i); return arr.map!(t => indecies[t]).array; }
long[] divisors(long n) { long[] ret; for (long i = 1; i * i <= n; i++) { if (n % i == 0) { ret ~= i; if (i * i != n) ret ~= n / i; } } return ret.sort.array; }
bool chmin(T)(ref T a, T b) { if (b < a) { a = b; return true; } else return false; }
bool chmax(T)(ref T a, T b) { if (b > a) { a = b; return true; } else return false; }
ulong comb(ulong a, ulong b) { if (b == 0) {return 1;}else{return comb(a - 1, b - 1) * a / b;}}
struct ModInt(uint MD) if (MD < int.max) {ulong v;this(string v) {this(v.to!long);}this(int v) {this(long(v));}this(long v) {this.v = (v%MD+MD)%MD;}void opAssign(long t) {v = (t%MD+MD)%MD;}static auto normS(ulong x) {return (x<MD)?x:x-MD;}static auto make(ulong x) {ModInt m; m.v = x; return m;}auto opBinary(string op:"+")(ModInt r) const {return make(normS(v+r.v));}auto opBinary(string op:"-")(ModInt r) const {return make(normS(v+MD-r.v));}auto opBinary(string op:"*")(ModInt r) const {return make((ulong(v)*r.v%MD).to!ulong);}auto opBinary(string op:"^^", T)(T r) const {long x=v;long y=1;while(r){if(r%2==1)y=(y*x)%MD;x=x^^2%MD;r/=2;} return make(y);}auto opBinary(string op:"/")(ModInt r) const {return this*memoize!inv(r);}static ModInt inv(ModInt x) {return x^^(MD-2);}string toString() const {return v.to!string;}auto opOpAssign(string op)(ModInt r) {return mixin ("this=this"~op~"r");}}
alias MInt1 = ModInt!(10^^9 + 7);
alias MInt9 = ModInt!(998_244_353);
string asAnswer(T ...)(T t) {
  string ret;
  foreach(i, a; t) {
    if (i > 0) ret ~= "\n";
    alias A = typeof(a);
    static if (isIterable!A && !is(A == string)) {
      string[] rets;
      foreach(b; a) rets ~= asAnswer(b);
      static if (isInputRange!A) ret ~= rets.joiner(" ").to!string; else ret ~= rets.joiner("\n").to!string; 
    } else {
      static if (is(A == float) || is(A == double) || is(A == real)) ret ~= "%.16f".format(a);
      else static if (is(A == bool)) ret ~= YESNO[a]; else ret ~= "%s".format(a);
    }
  }
  return ret;
}
void deb(T ...)(T t){ debug t.writeln; }
void outputForAtCoder(T)(T delegate() fn) {
  static if (is(T == void)) fn();
  else static if (is(T == string)) fn().writeln;
  else asAnswer(fn()).writeln;
}
void runSolver() {
  static import std.datetime.stopwatch;
  enum BORDER = "==================================";
  debug { BORDER.writeln; while(!stdin.eof) { "<<< Process time: %s >>>".writefln(std.datetime.stopwatch.benchmark!problem(1)); BORDER.writeln; } }
  else problem();
}
enum YESNO = [true: "Yes", false: "No"];

// -----------------------------------------------

auto asTuples(int L, T)(T matrix) {
  static if (__traits(compiles, L)) {
    return matrix.map!(row => mixin(format("tuple(%-(row[%s],%)])", L.iota)));
  } else {
    return matrix.map!(row => tuple());
  }
}
