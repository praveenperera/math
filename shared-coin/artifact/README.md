# The minimum probability that all return one in the PRISM shared coin

The accompanying paper studies the probability that all processes return one under the least favorable scheduler. The property is [C2](https://www.prismmodelchecker.org/casestudies/examples/coin8_c2.pctl) in the [PRISM shared coin](https://www.prismmodelchecker.org/casestudies/examples/coin8.nm). All processes participate. Each flip, write and read is a separate action.

## Check the eight certificates

Each directory under `cases` is named N-K. It contains the reachable count model (`coin.cem`), value bounds and progress ranks (`coin.txt`), and a single result row (`result.tsv`). The columns match `outcomes.tsv` after the case name. Use the Cert checker from the [TACAS 2025 artifact](https://doi.org/10.5281/zenodo.14626586). The following x86-64 Linux commands build the checker from the downloaded archive in a separate directory. Use Bash with GCC and the GMP development headers.

```bash
set -euo pipefail
work=$(mktemp -d)
(
  cd "$work"
  curl -fL https://zenodo.org/records/14626586/files/reachcert.zip -o reachcert.zip
  echo '9fa8139b6d3e6e798806ee1b95a10091  reachcert.zip' | md5sum -c -
  unzip -q reachcert.zip
  tar xf reachcert/src/dependencies/mlton*.tgz
  export PATH="$(echo "$PWD"/mlton-*/bin):$PATH"
  cd reachcert/src/certificate_checker_antlr
  mv Cert Cert.macos
  bash build.sh
)
checker="$work/reachcert/src/certificate_checker_antlr/Cert"
for d in cases/*; do
  echo "$d"
  "$checker" @MLton max-heap 3g -- "$d/coin.cem" "$d/coin.txt" | grep -Fx 'Certificate valid!'
done
```

Expect eight valid certificates. The checker validates each finite model. Section 4 proves that grouping processes preserves the probability. Sections 2 and 3 give the argument for arbitrary process counts.

## Regenerate the data

Use a stable Rust compiler with edition 2024 support. Run from this directory in Bash. The tool uses exact fractions. For the size-eight case the result is 4744005/16777216.

```bash
set -euo pipefail
cargo test --release --locked
cargo build --release --locked
exe="$PWD/target/release/coin"
for d in cases/*; do
  key=${d##*/}
  out=$(mktemp -d)
  (cd "$out" && "$exe" "${key%-*}" "${key#*-}" >result.tsv)
  for file in coin.cem coin.txt result.tsv; do
    cmp "$out/$file" "$d/$file"
  done
done
```

## Independent exact calculation

The supplied `coin.nm` describes the count model in PRISM syntax. For [Storm 2.0.0](https://github.com/stormchecker/storm/releases/tag/2.0.0) (tested with the Debian 13 package), after the build above, run the following from this directory. Change N and K for another row.

```bash
model="$PWD/coin.nm"
N=8
K=2
(
  cd "$(mktemp -d)"
  storm --prism "$model" --constants N=$N,K=$K --prop 'Pmin=? [F "target"]' --exact --certificate --cert:topological --cert:method ex-pi --buildfull --buildstateval --exportbuild model.json --exportresult result.json
  "$exe" "$N" "$K" model.json result.json
)
```

The comparison checks the state classes, target labels, action distributions and exact values. The program limits inputs to N from 1 through 12 and K from 2 through 64. Memory use grows with the reachable model. The general theorem does not depend on these implementation limits.

## Compare the older numerical tables

Section 3 compares four parameter pairs from Figure 2 of Kwiatkowska, Norman and Segala (2001). These four cases are separate from the eight benchmark certificates supplied here. Regenerate the values with the same executable. The last column is the exact fraction.

```bash
for pair in 2-64 4-32 8-16 10-8; do
  (
    tmp=$(mktemp -d) || exit 1
    trap 'rm -rf -- "$tmp"' EXIT
    cd "$tmp" && "$exe" "${pair%-*}" "${pair#*-}"
  ) || break
done
```

For the first two cases, evaluate the original labelled models from the TACAS archive with Storm 2.0.0. Use the Bash variable `work` from the checker setup above. The exact fractions should equal the last column from the generator.

```bash
for pair in 2-64 4-32; do
  model="$work/reachcert/qcomp/benchmarks/mdp/consensus/consensus.${pair%-*}.prism"
  storm --prism "$model" --constants "K=${pair#*-}" \
    --prop 'Pmin=? [ F ("finished" & "all_coins_equal_1") ]' --exact --buildfull
done
```

## Project the labelled models

Use the same archive, Storm installation and executable as above. For the six smaller instances, check the count of labelled states in each class and the available action distributions against the original model.

```bash
for pair in 2-2 2-4 2-8 2-16 4-2 4-4; do
  N=${pair%-*}
  K=${pair#*-}
  (
    cd "$(mktemp -d)"
    storm --prism "$work/reachcert/qcomp/benchmarks/mdp/consensus/consensus.$N.prism" \
      --constants "K=$K" --exact --buildfull --buildstateval --exportbuild original.json
    "$exe" "$N" "$K" original.json
    rm original.json
  )
done
```

The package name is `certified-reachability`. Its executable is `coin`. The [MIT license](LICENSE) applies to the code. The paper is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Evaluate the thirteen-process policy example

Run `cargo run --locked --release --example thirteen` to evaluate the finite sum in Theorem 1 for N = 13 and K = 2. It prints `60220707505/223338299392`. This calculation needs no graph construction. The size limits on the certificate generator do not apply to this example.
