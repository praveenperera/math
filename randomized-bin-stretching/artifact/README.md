# Reproduce the grid calculations

Use stable Rust with Cargo and edition 2024 support. The checker uses only the standard library. The commands below were tested with Rust 1.100.1. Run them in this directory.

```sh
sha256sum -c SHA256SUMS
cargo test --locked --offline --release
cargo run --locked --offline --release
```

The program checks each result with integer arithmetic and exits with an error if an assertion fails. Expected standard output follows.

```text
quarters states=478 moves=797 inputs=3048 full=1447 worst=19/16
thirds   bins=1 inputs=7 worst=3/3
thirds   bins=2 inputs=50 worst=7/6
thirds   bins=3 inputs=315 worst=7/6
thirds   bins=4 inputs=1956 worst=11/9
thirds   bins=5 inputs=12147 worst=11/9
thirds   bins=6 inputs=75542 worst=15/12
thirds   bins=7 inputs=470295 worst=15/12
```

## What is checked

- [Quarters](src/quarters.rs) generates the three policies in Section 4 of the paper from the empty state. For each feasible next size, it retains the first winning joint placement. A second traversal checks each individual placement, the common row bound and the exact worst cost with weights (1, 1, 2). The denominator 16 combines the weight sum and grid capacity. The 797 moves count distinct reachable state and item pairs. The input count includes every feasible nonempty order. Full inputs have total size 12 in quarter units.
- [Thirds](src/thirds.rs) runs all reservation policies in Section 3 on every feasible order for one through seven bins. It checks the load cap, the count of bins of load at least two, the successful reservation and the maximum sum of policy costs. Fractions retain denominator 3K. The proof for all bin counts is in the paper.
- [Offline enumeration](src/main.rs) fills each bin in turn and collects feasible item counts independently of the formulas used in the proofs. A test distinguishes two multisets with the same total volume but different feasibility.

The lower bounds and the claims about prescribed randomness have direct proofs in the [paper](../paper.pdf). The three quarter inputs are credited there to the [Lean formalization](https://github.com/google-deepmind/formal-papers-2024/blob/ddfd8d4fc6153b3db68d4d48a269a10cba85e6a3/arxiv/2405.19071/Papers/arxiv_2405_19071/LowerBounds.lean#L1245-L1300).

[MIT license](LICENSE)
