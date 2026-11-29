# Containers-KDTree

K-D Trees (K-Dimensional Trees) for Pharo that support arbitrary dimensional spaces (2D, 3D, 4D, N-D). They find the nearest neighbours of a point with average $O(\log N)$ time complexity.

The package offers two implementations:

| | `CTKDTree` | `CTBalancedKDTree` (and `CTIndexedKDTree`) |
| :--- | :--- | :--- |
| Origin | written for Pharo Containers (GSoC 2026) | imported from [PolyMath](https://github.com/PolyMathOrg/PolyMath) |
| Building | incremental: `add:`, `addAll:` | once, from all the points: `withAll:` |
| Shape | depends on the insertion order (no rebalancing) | always balanced (median split) |
| Changing the points | `add:` at any time | build a new tree |
| Queries | `nearest:`, `nearest:k:`, `includes:` | `nnSearch:i:` |
| Answers | points | points, or indices and squared distances with `CTIndexedKDTree` |
| Use it for | a set of points that changes over time, collection-like use | a fixed set of points searched many times |

`CTStupidNN` is a brute-force nearest-neighbour search, used as the reference in the tests.

[![CI](https://github.com/pharo-containers/Containers-KDTree/actions/workflows/CI.yml/badge.svg)](https://github.com/pharo-containers/Containers-KDTree/actions/workflows/CI.yml)
[![Pharo 13](https://img.shields.io/badge/Pharo-13-%23aac9ff.svg)](https://pharo.org)
[![Pharo 14](https://img.shields.io/badge/Pharo-14-%23aac9ff.svg)](https://pharo.org)
[![Pharo 15](https://img.shields.io/badge/Pharo-15-%23aac9ff.svg)](https://pharo.org)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## What is a K-D Tree?

In standard data structures, searching for a specific value in a one-dimensional list is easily optimized using a Binary Search Tree. However, when working with multi-dimensional data (such as 2D coordinates on a map or 3D points in a spatial simulation), standard search trees fail to efficiently calculate distances across multiple axes.

A **K-D Tree** solves this by cycling through the dimensions as you traverse deeper into the tree, partitioning space into distinct hyperplanes. This spatial indexing allows the algorithm to aggressively prune branches that are mathematically too far away to contain a nearest neighbor. This guarantees average $O(\log N)$ complexity for spatial queries, making it ideal for computational geometry, robotics point-cloud processing, and location-based services without the overhead of scanning every point in $O(N)$ time.

---

## Loading

To install `Containers-KDTree`, open the Playground (`Ctrl + O + W`) in your Pharo image and execute the following Metacello script:

```smalltalk
Metacello new
  baseline: 'ContainersKDTree';
  repository: 'github://pharo-containers/Containers-KDTree:v1.0.0/';
  load.
```

### If you want to depend on it

Add the following snippet to your own Metacello baseline:

```smalltalk
spec
  baseline: 'ContainersKDTree'
  with: [ spec repository: 'github://pharo-containers/Containers-KDTree:v1.0.0/' ].
```

---

## Basic Usage

```smalltalk
"Initialize a standard 2D tree"
tree := CTKDTree new.

"Or initialize a 3D tree for spatial mapping"
tree3D := CTKDTree new dimensions: 3.

"Add individual spatial points in O(log N)"
tree add: #(2 3).
tree add: #(5 4).
tree add: #(9 6).

"Find the single nearest neighbor to a query point in O(log N)"
tree nearest: #(9 2). "=> #(9 6)"

"Find the K nearest neighbors, returned sorted by closest distance"
tree nearest: #(9 2) k: 2. "=> An array of the 2 closest points"

"Check if a specific point exists in O(log N)"
tree includes: #(5 4). "=> true"
tree includes: #(1 1). "=> false"

"Check if the tree contains data"
tree isNotEmpty. "=> true"
```

### Building
You can build the tree efficiently from an existing collection of points:

```smalltalk
tree := CTKDTree new.
tree addAll: { #(4 7) . #(8 1) . #(7 2) }.
```

### Duplicate Handling
The tree fully supports duplicate points. Inserting identical coordinates will create distinct, valid nodes within the tree, and all duplicates will be evaluated normally during nearest-neighbor spatial queries.


### Safety & Error Handling
The tree enforces strict dimensionality and state checks to prevent silent failures during spatial computations.

```smalltalk
tree3D add: #(2 3). "Throws Error: Dimension mismatch. Expected 3D point."

emptyTree := CTKDTree new.
emptyTree nearest: #(1 1). "=> nil"
```

---

### Balanced and indexed trees

```smalltalk
"Build a balanced tree once from all the points"
tree := CTBalancedKDTree withAll: { #(2 3) . #(5 4) . #(9 6) . #(4 7) . #(8 1) . #(7 2) }.

"The nearest point, then the 2 nearest points, nearest first"
tree nnSearch: #(9 2) i: 1. "=> #(8 1)"
tree nnSearch: #(9 2) i: 2. "=> #(#(8 1) #(7 2))"

"CTIndexedKDTree answers positions in the original collection, with squared distances"
indexed := CTIndexedKDTree withAll: { #(2 3) . #(5 4) . #(9 6) . #(4 7) . #(8 1) . #(7 2) }.
indexed nnSearch: #(9 2) i: 1. "=> 5"
indexed nnSearch: #(9 2) i: 2. "=> #(#(5 2.0) #(6 4.0))"
```

The class-side `example…` and `instance…` methods of `CTKDTree`, `CTBalancedKDTree` and `CTIndexedKDTree` show the same queries.

## Time & Space Complexity

| Operation | Average Time Complexity | Space Complexity |
| :--- | :--- | :--- |
| `addAll:` (Bulk Build) | $O(N \log N)$ | $O(N)$ |
| `add:` | $O(\log N)$ | $O(1)$ per node |
| `includes:` | $O(\log N)$ | $O(1)$ |
| `nearest:` | $O(\log N)$ | $O(1)$ |
| `nearest:k:`| $O(\log N)$ | $O(K)$ |
| **Memory footprint** | | **$O(N)$ Nodes** |

**Performance Note:** This implementation follows the standard incremental KD-tree insertion algorithm and **does not automatically rebalance** the tree. The $O(\log N)$ search complexity assumes a randomized or reasonably balanced insertion order. Inserting pre-sorted data will cause the tree to become unbalanced, degrading traversal performance toward $O(N)$. For static datasets, use `addAll:` with randomized data to ensure optimal spatial partitioning.

---

## Benchmarks

The `Benchmarks` group (`Containers-KDTree-Benchmarks`, loaded by default) holds two sets of benchmarks:

- the `CTKDTree` benchmarks and simulations below (`CTKDTreeBenchmarker`);
- `CTBalancedKDTreeBenchmark`, from PolyMath, which builds and searches `CTIndexedKDTree`s against `CTStupidNN`. It uses [SMark](https://github.com/smarr/SMark), which the baseline loads:

```smalltalk
CTBalancedKDTreeBenchmark run: 5 with: Array.
CTBalancedKDTreeBenchmark fastRun: 5 with: Float32Array.
```

To load only the trees, without the benchmarks and SMark, load the `Core` group:

```smalltalk
Metacello new
  baseline: 'ContainersKDTree';
  repository: 'github://pharo-containers/Containers-KDTree:v1.0.0/';
  load: 'Core'.
```

### Performance of `CTKDTree`

Benchmarks measure the core tree construction and multi-dimensional query operations in isolation. By optimizing the traversal logic and dynamically managing bounded priority queues for K-nearest queries, the garbage collection (GC) overhead is minimized.

| Workload | Execution Time (ms) | Full GC Time | Incremental GC Time |
| :--- | :--- | :--- | :--- |
| **100,000 Insertions** *(Bulk)* | 97.762 ms | 0.0 ms | 24.0 ms |
| **10,000 Nearest Queries** *(100k Grid)* | 49.076 ms | 0.0 ms | 3.0 ms |
| **10,000 K-Nearest Queries** *(K=5, 100k Grid)* | 116.952 ms | 0.0 ms | 10.0 ms |
| **Robotics Simulation** *(1k Queries vs 50k 3D Map)* | 12.517 ms | 0.0 ms | 0.0 ms |
| **Location Services** *(5k Queries vs 100k 2D Grid)*| 34.396 ms | 0.0 ms | 0.0 ms |

**Conclusion:** The optimized spatial distance pruning allows tens of thousands of complex nearest-neighbor and bounded K-nearest calculations to execute in a fraction of a second. The 0.0 ms Full GC times across all query benchmarks prove a highly stable memory footprint with zero mid-traversal garbage collection stalls.

---

## Credits

- The KD-tree implementation, its tests and benchmarks were written by [HossamSaberr](https://github.com/HossamSaberr) during Google Summer of Code 2026.
- The original KD-tree comes from [PolyMath](https://github.com/PolyMathOrg/PolyMath) (`Math-KDTree`), by the PolyMath community, under the MIT license.

## Contributing

This library is part of the [Pharo Containers](https://github.com/pharo-containers) project. Contributions are welcome, whether implementing additional functional combinators, improving test coverage, or enhancing documentation. Please open an issue or pull request on GitHub.