void main() { runSolver(false); }

void problem() {
  auto A = scan!ulong;
  auto B = scan!ulong;
  auto K = scan!ulong;

  auto solve() {
    if (gcd(A, 10) != 1) return -1;
    
    long[] cycle;
    auto indicies = new ulong[](A);
    indicies[] = -1;
    for(long x = 9 % A; indicies[x] == -1; x = (10 * x + 9) % A) {
      indicies[x] = cycle.length.to!int;
      cycle ~= x;
    }

    long[] cycleB;
    auto indiciesB = new ulong[](B);
    {
      indiciesB[] = -1;
      long mul = powmod(10UL, cycle.length, B);
      long add = (B + powmod(10UL, cycle.length, B) - 1) % B;
      for(long x = (B + powmod(10UL, indicies[0] + 1, B) - 1) % B; indiciesB[x] == -1; x = ((x * mul) + add) % B) {
        indiciesB[x] = cycleB.length.to!int;
        cycleB ~= x;
      }
    }

    if (indiciesB[0] == -1) {
      long times = indicies[0] + 1 + (K - 1) * cycle.length;
      MInt9 ans = MInt9(10) ^^ times - MInt9(1);
      return ans.v.to!long;
    }

    if (cycleB.length == 1) return -1;

    long offset = indicies[0] + 1;
    long times;
    auto rest = K - 1;

    [cycleB.length, indiciesB[0], rest, times].deb;
    if (indiciesB[0] <= rest) {
      times += indiciesB[0] + 1;
      rest -= indiciesB[0];
    }
    [cycleB.length, indiciesB[0], rest, times].deb;

    times += (rest / (cycleB.length - 1)) * cycleB.length;
    rest %= cycleB.length - 1;
    [cycleB.length, indiciesB[0], rest, times].deb;

    times += rest;
    [cycleB.length, indiciesB[0], rest, times].deb;

    [offset + times * cycle.length].deb;
    MInt9 ans = (MInt9(10) ^^ (offset + times * cycle.length)) - MInt9(1);
    return ans.v.to!long;
  }

  outputForAtCoder(&solve);
}

// ----------------------------------------------

import std, core.bitop;
string scan(){ static string[] ss; while(!ss.length) ss = readln.chomp.split; string res = ss[0]; ss.popFront; return res; }
T scan(T)(){ return scan.to!T; }
T[] scan(T)(long n){ return n.iota.map!(i => scan!T()).array; }
T[] compress(T)(T[] arr, T origin = T.init) { T[T] indecies; arr.dup.sort.uniq.enumerate(origin).each!((i, t) => indecies[t] = i); return arr.map!(t => indecies[t]).array; }
long[] divisors(long n) { long[] ret; for (long i = 1; i * i <= n; i++) { if (n % i == 0) { ret ~= i; if (i * i != n) ret ~= n / i; } } return ret.sort.array; }
bool chmin(T)(ref T a, T b) { if (b < a) { a = b; return true; } else return false; }
bool chmax(T)(ref T a, T b) { if (b > a) { a = b; return true; } else return false; }
ulong comb(ulong a, ulong b) { if (b == 0) {return 1;}else{return comb(a - 1, b - 1) * a / b;}}
void deb(T ...)(T t){ debug t.writeln; }
void outputForAtCoder(T)(T delegate() fn) {
  static if (is(T == void)) fn();
  else static if (is(T == string)) fn().writeln;
  else asAnswer(fn()).writeln;
}
void runSolver(bool multiCase = false) {
  static import std.datetime.stopwatch;
  debug { if (multiCase) writeln("! Run as multi-case"); }
  enum BORDER = "==================================";
  debug { BORDER.writeln; while(!stdin.eof) { "<<< Process time: %s >>>".writefln(std.datetime.stopwatch.benchmark!problem(multiCase ? scan!int : 1)); BORDER.writeln; } }
  else foreach(_; 0..multiCase ? scan!int : 1) problem();
}
enum YESNO = [true: "Yes", false: "No"];

// -----------------------------------------------

struct ModInt(uint MD) if (MD < int.max) {
  ulong v;
  this(string v) {this(v.to!long);}
  this(int v) {this(long(v));}
  this(long v) {this.v = (v%MD+MD)%MD;}
  void opAssign(long t) {v = (t%MD+MD)%MD;}
  static auto normS(ulong x) {return (x<MD)?x:x-MD;}
  static auto make(ulong x) {ModInt m; m.v = x; return m;}
  auto opBinary(string op:"+")(ModInt r) const {return make(normS(v+r.v));}
  auto opBinary(string op:"-")(ModInt r) const {return make(normS(v+MD-r.v));}
  auto opBinary(string op:"*")(ModInt r) const {return make((ulong(v)*r.v%MD).to!ulong);}
  static long pow(long x, long n) { long ans = 1; while (n > 0) { if ((n & 1) == 1) {ans = ans * x % MD;} x = x * x % MD; n >>= 1;} return ans;}
  auto opBinary(string op:"^^", T)(T r) const {return make(pow(v, r));}
  auto opBinary(string op:"/")(ModInt r) const {return this*memoize!inv(r);}
  static ModInt inv(ModInt x) {return x^^(MD-2);}
  string toString() const {return v.to!string;}
  auto opOpAssign(string op)(ModInt r) {return mixin ("this=this"~op~"r");}

  static long[] factorials = [1], invFactorials = [1];
  static void provisionFactorial(int limit) {
    if (factorials.length >= limit) return;

    auto l = factorials.length;
    factorials.length = limit;
    invFactorials.length = limit;
    foreach(i; l..limit) {
      factorials[i] = (factorials[i - 1] * i) % MD;
      invFactorials[i] = pow(factorials[i], MD - 2) % MD;
    }
  }
  static ModInt factorial(int n) {
    provisionFactorial(n + 1);
    return ModInt(factorials[n]);
  }
  static ModInt combine(int n, int k) {
    if (n < k) return ModInt(1);
    provisionFactorial(n + k + 1);
    return ModInt(factorials[n] * invFactorials[k] % MD * invFactorials[n - k] % MD);
  }
  static ModInt combineNaive(long n, long k) {
    if (k < 0 || k > n) return ModInt(0);
    
    ModInt ret = ModInt(1);
    k = min(k, n - k);

    foreach(x; 0..k) {
      ret *= ModInt(n) - ModInt(x);
      ret /= ModInt(x + 1);
    }
    return ret;
  }
}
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

auto asTuples(int L, T)(T matrix) {
  static if (__traits(compiles, L)) {
    return matrix.map!(row => mixin(format("tuple(%-(row[%s],%)])", L.iota)));
  } else {
    return matrix.map!(row => tuple());
  }
}

struct LinearSieze {
  int limit;
  int[] primes;
  int[] spf;

  this(int limit) {
    this.limit = limit;
    spf = new int[](limit + 1);

    foreach(d; iota(2, limit + 1)) {
      if (spf[d] == 0) {
        spf[d] = d;
        primes ~= d;
      }

      foreach(p; primes) {
        if (p * d > limit || p > spf[d]) break; else spf[p * d] = p;
      }
    }
  }

  alias Factors = Tuple!(int, int)[];
  Factors factors(int n) {
    Factors ret;
    for(auto prime = spf[n]; prime > 1;) {
      int count;
      while(n % prime == 0) {
        count++;
        n /= prime;
      }

      ret ~= tuple(prime, count);
      prime = spf[n];
    }
    return ret;
  }
}
