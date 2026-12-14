# How many deterministic policies does randomized online bin stretching need?

Praveen Perera · December 14, 2026 · [Zenodo](https://doi.org/10.5281/zenodo.25212111) · [BibTeX](../papers.bib)

[Read the paper](paper.pdf) · [Typst source](paper.typ) · [Reproduce the results](artifact/)

An online algorithm must place each item before it sees the next one. An offline packing fits in **m** unit bins. How many deterministic policies must the algorithm choose among to minimize its worst expected maximum load?

For items of size 1/3, 2/3 or 1, the answer is **K = ⌊m/2⌋ + 1**. A uniform choice gives the exact value 4/3 − 1/(3K). With fewer policies the cost is at least 4/3. For three bins and items of size 1/4, 1/2, 3/4 or 1, three policies attain 19/16. With only two, the best value is 5/4. The lower bounds apply to arbitrary sizes. The constructions are specific to their grids.

To rebuild the PDF, run `typst compile paper.typ paper.pdf` here with Typst 0.15.1 and its bundled fonts.

The paper and its source are available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The companion code uses the [MIT license](artifact/LICENSE).

[All papers](../)
