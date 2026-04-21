"""
Knuth equivalence graph for words over {1, 2, ..., n}.

Elementary Knuth relations on consecutive triples at positions (i, i+1, i+2):

  K1:  xzy  <-->  zxy   when  x <= y < z   (swap positions i,   i+1)
  K2:  yzx  <-->  yxz   when  x < y  <= z  (swap positions i+1, i+2)

Both conditions collapse to a single check in each case:

  K1 fires when  min(a,b) <= c < max(a,b)
  K2 fires when  min(b,c) <  a <= max(b,c)
"""


def knuth_neighbors(word):
    """
    Return [(neighbor_word, label)] for every single elementary Knuth step
    reachable from *word*.

    Labels have the form 'K1@i' or 'K2@i', where i is the 0-based index of
    the leftmost letter of the triple that was transformed.
    """
    w = list(word)
    n = len(w)
    result = []
    for i in range(n - 2):
        a, b, c = w[i], w[i+1], w[i+2]

        # K1: xzy <-> zxy  when  x <= y < z  =>  min(a,b) <= c < max(a,b)
        if min(a, b) <= c < max(a, b):
            nw = w[:]
            nw[i], nw[i+1] = nw[i+1], nw[i]
            result.append((tuple(nw), f'K1@{i}'))

        # K2: yzx <-> yxz  when  x < y <= z  =>  min(b,c) < a <= max(b,c)
        if min(b, c) < a <= max(b, c):
            nw = w[:]
            nw[i+1], nw[i+2] = nw[i+2], nw[i+1]
            result.append((tuple(nw), f'K2@{i}'))

    return result


def knuth_equivalence_graph(start_word):
    """
    Build the labeled graph of the Knuth equivalence class of *start_word*.

    Vertices  -- words in the class, represented as tuples of integers.
    Edges     -- pairs of words related by a single elementary Knuth step,
                 labeled 'K1@i' or 'K2@i'.

    The graph may have multiple edges between the same pair of vertices if
    more than one relation at different positions connects them.

    Parameters
    ----------
    start_word : sequence of positive integers

    Returns
    -------
    A SageMath Graph with edge labels.
    """
    start = tuple(start_word)
    visited = {start}
    queue = [start]

    # BFS to discover the full equivalence class.
    while queue:
        word = queue.pop(0)
        for neighbor, _label in knuth_neighbors(word):
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)

    G = Graph(multiedges=True, loops=False)
    G.add_vertices(list(visited))

    # Add each undirected edge exactly once.
    seen = set()
    for word in visited:
        for neighbor, label in knuth_neighbors(word):
            # Canonical key: sort the two endpoints so (u,v) == (v,u).
            key = (min(word, neighbor), max(word, neighbor), label)
            if key not in seen:
                seen.add(key)
                G.add_edge(word, neighbor, label)

    return G


# ---------------------------------------------------------------------------
# Example usage
# ---------------------------------------------------------------------------
if __name__ == '__main__':
    examples = [
        (1, 3, 2),
        (2, 1, 3, 2),
        (1, 2, 3, 1, 2),
    ]

    for w in examples:
        G = knuth_equivalence_graph(w)
        print(f"Knuth class of {w}:  {G.order()} words,  {G.size()} edges")
        for u, v, lbl in sorted(G.edges()):
            print(f"  {u}  --[{lbl}]--  {v}")
        print()
        G.show(
            edge_labels=True,
            vertex_size=800,
            title=f"Knuth class of {w}",
        )
