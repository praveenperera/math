# The minimum probability that all return one in the PRISM shared coin

Praveen Perera · December 14, 2026 · [BibTeX](../papers.bib) · [Zenodo](https://doi.org/10.5281/zenodo.25211451)

A scheduler observes each coin flip and can delay the write. How small can it make the probability that every process returns one? The paper gives the exact minimum from every reachable state of the full-participation model. It proves optimality by comparing schedules on the same sequence of flips.

[Read the paper](paper.pdf) · [Typst source](paper.typ) · [Reproduce the checks](artifact/) · [Exact values](artifact/outcomes.tsv)

For 13 processes with K = 2 the formula gives 60220707505/223338299392, or about 0.269639. The [worked example](artifact/examples/thirteen.rs) evaluates the finite sum directly. The [eight certificates](artifact/cases/) check the full state values on smaller benchmark instances.

The paper is available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The code uses the [MIT license](artifact/LICENSE).

[All papers](../)
