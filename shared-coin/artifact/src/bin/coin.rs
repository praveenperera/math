//! Produce a shared-coin certificate directly from the write-delay recurrence
use color_eyre::eyre::{Result, ensure};
use num::{BigInt, BigRational as Q, One, Zero};
use serde::Deserialize;
use std::{
    collections::{BTreeSet, HashMap},
    env,
    fs::{self, File},
    io::{BufWriter, Write},
};

#[derive(Debug, Copy, Clone, Eq, PartialEq, Hash, Ord, PartialOrd, Deserialize)]
struct State {
    x: i32,
    f: i32,
    t: i32,
    h: i32,
    c: i32,
    z: i32,
    o: i32,
}
type Action = Vec<State>;

impl State {
    fn actions(self, n: i32, cap: i32) -> Vec<Action> {
        let Self {
            x,
            f,
            t,
            h,
            c,
            z,
            o,
        } = self;
        let mut a = Vec::new();
        if f > 0 {
            a.push(vec![
                Self {
                    f: f - 1,
                    t: t + 1,
                    ..self
                },
                Self {
                    f: f - 1,
                    h: h + 1,
                    ..self
                },
            ]);
        }
        if t > 0 && x > 0 {
            a.push(vec![Self {
                x: x - 1,
                t: t - 1,
                c: c + 1,
                ..self
            }]);
        }
        if h > 0 && x < cap {
            a.push(vec![Self {
                x: x + 1,
                h: h - 1,
                c: c + 1,
                ..self
            }]);
        }
        if c > 0 {
            let mut next = Self { c: c - 1, ..self };
            if x <= n {
                next.z += 1;
            } else if x >= cap - n {
                next.o += 1;
            } else {
                next.f += 1;
            }
            a.push(vec![next]);
        }
        if z + o == n {
            a.push(vec![self]);
        }
        a
    }

    fn orbit(self, n: i32) -> u128 {
        let factorial = |a: i32| (1..=a as u128).product::<u128>();
        factorial(n)
            / [self.f, self.t, self.h, self.c, self.z, self.o]
                .map(factorial)
                .iter()
                .product::<u128>()
    }
}

struct Formula {
    n: i32,
    width: i32,
    cache: HashMap<(i32, i32, i32), Q>,
}
impl Formula {
    // d counts distance above failure after writing pending tails
    // m counts active processes without a held head, f counts unused flips
    fn p(&mut self, d: i32, m: i32, f: i32) -> Q {
        if d <= 0 {
            return Q::zero();
        }
        if d >= self.width && (f == 0 || d - self.width >= f) {
            return Q::one();
        }
        if d < self.width && m <= 1 {
            return Q::new((d + i32::from(m == 0)).into(), self.width.into());
        }
        let free = if d >= self.width { f } else { 0 };
        let key = (d, m, free);
        if let Some(v) = self.cache.get(&key) {
            return v.clone();
        }
        let next = (free - 1).max(0);
        let v = (self.p(d - 1, m, next) + self.p(d, m - 1, next)) / BigInt::from(2);
        self.cache.insert(key, v.clone());
        v
    }
    fn value(&mut self, s: State) -> Q {
        if s.z > 0 {
            return Q::zero();
        }
        if s.o == self.n {
            return Q::one();
        }
        self.p(s.x - self.n - s.t, self.n - s.o - s.h, s.f)
    }
}

struct Graph {
    states: Vec<State>,
    rows: Vec<Vec<Vec<usize>>>,
}
impl Graph {
    fn build(n: i32, k: i32) -> Self {
        let root = State {
            x: (k + 1) * n,
            f: n,
            t: 0,
            h: 0,
            c: 0,
            z: 0,
            o: 0,
        };
        let mut states = vec![root];
        let mut index = HashMap::from([(root, 0)]);
        let mut rows = vec![];
        while rows.len() < states.len() {
            let a = states[rows.len()].actions(n, 2 * root.x);
            assert!(!a.is_empty());
            rows.push(
                a.into_iter()
                    .map(|row| {
                        row.into_iter()
                            .map(|t| {
                                *index.entry(t).or_insert_with(|| {
                                    states.push(t);
                                    states.len() - 1
                                })
                            })
                            .collect()
                    })
                    .collect(),
            );
        }
        Self { states, rows }
    }

    fn produce(&self, n: i32, k: i32) -> Result<Vec<String>> {
        let mut formula = Formula {
            n,
            width: 2 * k * n,
            cache: HashMap::new(),
        };
        let mut ranks = vec![None; self.states.len()];
        let mut targets = Vec::new();
        for (i, s) in self.states.iter().enumerate() {
            if s.o == n {
                ranks[i] = Some(0u32);
                targets.push(i);
            }
        }
        loop {
            let mut changed = false;
            for (i, actions) in self.rows.iter().enumerate().rev() {
                if ranks[i].is_none()
                    && actions
                        .iter()
                        .all(|a| a.iter().any(|&t| ranks[t].is_some()))
                {
                    let largest = actions
                        .iter()
                        .map(|a| a.iter().filter_map(|&t| ranks[t]).min().unwrap())
                        .max()
                        .unwrap();
                    ranks[i] = Some(largest + 1);
                    changed = true;
                }
            }
            if !changed {
                break;
            }
        }
        let mut model = BufWriter::new(File::create("coin.cem")?);
        let mut cert = BufWriter::new(File::create("coin.txt")?);
        let mut values = Vec::new();
        let actions: usize = self.rows.iter().map(Vec::len).sum();
        let edges: usize = self.rows.iter().flatten().map(Vec::len).sum();
        writeln!(model, "{} {actions}", self.states.len())?;
        write!(cert, "reach min {}", targets.len())?;
        for i in targets {
            write!(cert, " {i}")?;
        }
        writeln!(cert, " vectors")?;
        for (i, &s) in self.states.iter().enumerate() {
            let value = formula.value(s);
            ensure!(value.is_zero() == ranks[i].is_none(), "support at {s:?}");
            let rank = ranks[i].map_or_else(|| "inf".to_string(), |v| v.to_string());
            writeln!(cert, "{i} {value} {rank} {value}")?;
            values.push(value.to_string());
            for (a, row) in self.rows[i].iter().enumerate() {
                write!(model, "{i} {a}")?;
                let p = if row.len() == 1 { "1" } else { "1/2" };
                for j in row {
                    write!(model, " ({j} {p})")?;
                }
                writeln!(model, " 0")?;
            }
        }
        cert.flush()?;
        model.flush()?;
        let labelled = self.states.iter().map(|s| s.orbit(n)).sum::<u128>();
        println!(
            "{n}\t{k}\t{labelled}\t{}\t{actions}\t{edges}\t{}",
            self.states.len(),
            values[0]
        );
        Ok(values)
    }

    fn compare(&self, model: &str, cert: &str, n: i32, values: &[String]) -> Result<()> {
        let states: Vec<Storm> = serde_json::from_slice(&fs::read(model)?)?;
        let result: Bounds = serde_json::from_slice(&fs::read(cert)?)?;
        let ids: HashMap<_, _> = states.iter().map(|r| (r.s, r.id)).collect();
        ensure!(
            states.len() == self.states.len()
                && ids.len() == states.len()
                && result.lower.values.len() == ids.len()
                && result.upper.values.len() == ids.len(),
            "incomplete vectors or graph"
        );
        for (i, s) in self.states.iter().enumerate() {
            let id = ids[s];
            let row = &states[id];
            ensure!(row.id == id && row.s == *s, "state ordering");
            ensure!(
                row.lab.iter().any(|l| l == "target") == (s.o == n)
                    && row.lab.iter().any(|l| l == "init") == (i == 0),
                "label at {s:?}"
            );
            let mut actual = BTreeSet::new();
            for a in &row.c {
                let mut r = Vec::new();
                for t in &a.succ {
                    ensure!(
                        t.prob == if a.succ.len() == 1 { "1" } else { "1/2" },
                        "edge mass"
                    );
                    r.push(t.id);
                }
                r.sort_unstable();
                actual.insert(r);
            }
            let expected = self.rows[i]
                .iter()
                .map(|a| {
                    let mut r = a.iter().map(|&j| ids[&self.states[j]]).collect::<Vec<_>>();
                    r.sort_unstable();
                    r
                })
                .collect::<BTreeSet<_>>();
            ensure!(
                expected == actual && actual.len() == row.c.len(),
                "actions at {s:?}"
            );
            ensure!(
                result.lower.values[id] == values[i] && result.upper.values[id] == values[i],
                "at {s:?} expected {}, Storm {}",
                values[i],
                result.lower.values[id]
            );
        }
        Ok(())
    }
}

#[derive(Deserialize)]
struct Storm {
    id: usize,
    s: State,
    lab: Vec<String>,
    c: Vec<Choice>,
}
#[derive(Deserialize)]
struct Choice {
    succ: Vec<Edge>,
}
#[derive(Deserialize)]
struct Edge {
    id: usize,
    prob: String,
}
#[derive(Deserialize)]
struct Bounds {
    lower: Values,
    upper: Values,
}
#[derive(Deserialize)]
struct Values {
    values: Vec<String>,
}

#[derive(Deserialize)]
struct ProcessRow {
    id: usize,
    s: HashMap<String, i32>,
    lab: Vec<String>,
    c: Vec<Choice>,
}

impl ProcessRow {
    fn project(&self, n: i32) -> Result<State> {
        let mut s = State {
            x: self.s["counter"],
            f: 0,
            t: 0,
            h: 0,
            c: 0,
            z: 0,
            o: 0,
        };
        for i in 1..=n {
            match (self.s[&format!("pc{i}")], self.s[&format!("coin{i}")]) {
                (0, 0) => s.f += 1,
                (1, 0) => s.t += 1,
                (1, 1) => s.h += 1,
                (2, 0) => s.c += 1,
                (3, 0) => s.z += 1,
                (3, 1) => s.o += 1,
                _ => color_eyre::eyre::bail!("unreachable local state"),
            }
        }
        Ok(s)
    }
}

fn project(graph: &Graph, n: i32, file: &str) -> Result<()> {
    let rows: Vec<ProcessRow> = serde_json::from_slice(&fs::read(file)?)?;
    let states = rows
        .iter()
        .map(|r| r.project(n))
        .collect::<Result<Vec<_>>>()?;
    let index = graph
        .states
        .iter()
        .enumerate()
        .map(|(i, s)| (*s, i))
        .collect::<HashMap<_, _>>();
    let mut multiplicities = vec![0u128; index.len()];
    for (id, r) in rows.iter().enumerate() {
        let s = states[id];
        let i = index[&s];
        multiplicities[i] += 1;
        let has = |name: &str| r.lab.iter().any(|l| l == name);
        ensure!(
            r.id == id
                && (has("finished") && has("all_coins_equal_1")) == (s.o == n)
                && has("init") == (i == 0),
            "bad label"
        );
        let mut actual = BTreeSet::new();
        for a in &r.c {
            let mut dest = Vec::new();
            for e in &a.succ {
                ensure!(
                    e.prob == if a.succ.len() == 1 { "1" } else { "1/2" },
                    "edge mass"
                );
                dest.push(index[&states[e.id]]);
            }
            dest.sort_unstable();
            actual.insert(dest);
        }
        let expected = graph.rows[i]
            .iter()
            .cloned()
            .map(|mut a| {
                a.sort_unstable();
                a
            })
            .collect::<BTreeSet<_>>();
        ensure!(actual == expected, "projection at {id}");
    }
    for (s, count) in graph.states.iter().zip(multiplicities) {
        ensure!(count == s.orbit(n), "orbit at {s:?}");
    }
    Ok(())
}

fn main() -> Result<()> {
    let args = env::args().collect::<Vec<_>>();
    ensure!(
        (3..=5).contains(&args.len()),
        "usage: coin N K [original.json | count.json count-cert.json]"
    );
    let n = args[1].parse()?;
    let k = args[2].parse()?;
    ensure!(
        (1..=12).contains(&n) && (2..=64).contains(&k),
        "use N=1..12 and K=2..64"
    );
    let g = Graph::build(n, k);
    let v = g.produce(n, k)?;
    if args.len() == 4 {
        project(&g, n, &args[3])?;
    }
    if args.len() == 5 {
        g.compare(&args[3], &args[4], n, &v)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn matches_archive_and_handles_delayed_decisions() {
        let mut formula = Formula {
            n: 8,
            width: 32,
            cache: HashMap::new(),
        };
        let mut s = State {
            x: 24,
            f: 8,
            t: 0,
            h: 0,
            c: 0,
            z: 0,
            o: 0,
        };
        assert_eq!(formula.value(s), Q::new(4744005.into(), 16777216.into()));
        s = State {
            x: 40,
            f: 1,
            t: 0,
            h: 6,
            c: 1,
            z: 0,
            o: 0,
        };
        assert_eq!(
            formula.value(s),
            (Q::one() + formula.p(31, 2, 0)) / BigInt::from(2)
        );
        assert!(formula.value(s) < Q::one());
        s.x = 41;
        assert_eq!(formula.value(s), Q::one());
        s = State {
            x: 9,
            f: 0,
            t: 1,
            h: 7,
            c: 0,
            z: 0,
            o: 0,
        };
        assert_eq!(formula.value(s), Q::zero());
    }
}
