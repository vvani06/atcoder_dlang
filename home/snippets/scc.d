
int[][] scc(int[][] graph) {
  bool[] visited = new bool[](graph.length);
  int[] depth = new int[](graph.length);
  int d;

  int dfsForward(int cur) {
    if (visited[cur]) return 0;
    visited[cur] = true;
    
    foreach(next; graph[cur]) {
      dfsForward(next);
    }
    return depth[cur] = ++d;
  }
  foreach(i; 0..graph.length.to!int) dfsForward(i);
  depth.deb;

  auto revGraph = new int[][](graph.length, 0);
  foreach(u, v; graph.enumerate(0)) foreach(w; v) revGraph[w] ~= u;

  visited[] = false;
  int[][] cycles;
  foreach(f; depth.enumerate(0).array.sort!"a[1] > b[1]".map!"a[0]") {
    int[] route;
    bool dfsRetro(int cur) {
      if (visited[cur]) return false;
      
      visited[cur] = true;
      route ~= cur;
      foreach(next; revGraph[cur]) {
        if (dfsRetro(next)) break;
      }
      return true;
    }

    if (!visited[f]) {
      dfsRetro(f);
      cycles ~= route;
    }
  }

  return cycles;
}
