use std::collections::{BTreeMap, BTreeSet};

type Counts = [usize; 4];
type Loads = [[usize; 3]; 3];

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
struct State {
    counts: Counts,
    loads: Loads,
}

const ROOT: State = State {
    counts: [0; 4],
    loads: [[0; 3]; 3],
};
type Moves = BTreeMap<usize, State>;

enum ResultAt {
    Losing,
    Winning(Moves),
}

fn solve(state: State, table: &mut BTreeMap<State, ResultAt>) -> bool {
    if let Some(result) = table.get(&state) {
        return matches!(result, ResultAt::Winning(_));
    }
    let peaks = state.loads.map(|l| l[2]);
    if ![[4, 5, 5], [5, 4, 5], [6, 5, 4]]
        .iter()
        .any(|row| (0..3).all(|i| peaks[i] <= row[i]))
    {
        return false;
    }
    let mut moves = Moves::new();
    for x in (1..=4).rev() {
        let mut counts = state.counts;
        counts[x - 1] += 1;
        let [p, q, r, s] = counts;
        if p + 2 * q + 3 * r + 4 * s > 12 || s + r + q.div_ceil(2) > 3 {
            continue;
        }
        let choice = (0..27)
            .map(|mut code| {
                let mut loads = state.loads;
                for triple in &mut loads {
                    triple[code % 3] += x;
                    triple.sort_unstable();
                    code /= 3;
                }
                State { counts, loads }
            })
            .find(|child| solve(*child, table));
        let Some(child) = choice else {
            table.insert(state, ResultAt::Losing);
            return false;
        };
        moves.insert(x, child);
    }
    table.insert(state, ResultAt::Winning(moves));
    true
}

#[derive(Default)]
struct Audit {
    states: BTreeSet<State>,
    pairs: usize,
    inputs: usize,
    full: usize,
    worst: usize,
}

impl Audit {
    fn visit(&mut self, state: State, table: &BTreeMap<State, ResultAt>, valid: &BTreeSet<Counts>) {
        let ResultAt::Winning(moves) = &table[&state] else {
            panic!("reachable loss")
        };
        if self.states.insert(state) {
            self.pairs += moves.len();
        }
        let [p, q, r, s] = state.counts;
        self.full += usize::from(p + 2 * q + 3 * r + 4 * s == 12);
        let [a, b, c] = state.loads.map(|l| l.into_iter().max().unwrap());
        assert!(
            (a <= 4 && b <= 5 && c <= 5)
                || (a <= 5 && b <= 4 && c <= 5)
                || (a <= 6 && b <= 5 && c <= 4)
        );
        self.worst = self.worst.max(a + b + 2 * c);
        for x in 1..=4 {
            let mut next = state.counts;
            next[x - 1] += 1;
            assert_eq!(moves.contains_key(&x), valid.contains(&next));
            if let Some(child) = moves.get(&x) {
                assert_eq!(child.counts, next);
                // check each component separately without decoding the joint action
                for (before, after) in state.loads.into_iter().zip(child.loads) {
                    assert!((0..3).any(|j| {
                        let mut bins = before;
                        bins[j] += x;
                        bins.sort_unstable();
                        bins == after
                    }));
                }
                self.inputs += 1;
                self.visit(*child, table, valid);
            }
        }
    }
}

pub(super) fn check() {
    let mut table = BTreeMap::new();
    assert!(solve(ROOT, &mut table));
    let mut audit = Audit::default();
    audit.visit(ROOT, &table, &super::feasible(3));
    let Audit {
        states,
        pairs,
        inputs,
        full,
        worst,
    } = audit;
    assert_eq!(
        (states.len(), pairs, inputs, full, worst),
        (478, 797, 3048, 1447, 19)
    );
    println!(
        "quarters states={} moves={pairs} inputs={inputs} full={full} worst={worst}/16",
        states.len()
    );
}
