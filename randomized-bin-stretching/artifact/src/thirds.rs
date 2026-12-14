use std::collections::BTreeSet;

#[derive(Clone, Copy)]
enum Mode {
    Reserve(usize),
    Released,
}

#[derive(Clone)]
struct Policy {
    bins: Vec<u8>,
    mode: Mode,
}

fn choose(bins: &[u8], start: usize, order: &[u8]) -> Option<usize> {
    order.iter().find_map(|load| {
        bins[start..]
            .iter()
            .position(|v| v == load)
            .map(|i| i + start)
    })
}

impl Policy {
    fn insert(&mut self, [p, q, _]: [usize; 3], size: usize) {
        let choice = match self.mode {
            Mode::Released => None,
            Mode::Reserve(a) => match size {
                1 if p < a => Some(p),
                2 if q < a => Some(q),
                1 => choose(&self.bins, a, &[2, 1, 0]),
                2 if q == a => choose(&self.bins, a, &[1, 0]),
                3 => choose(&self.bins, a, &[0]),
                _ => None,
            },
        };
        let bin = choice.unwrap_or_else(|| {
            self.mode = Mode::Released;
            let order: &[u8] = match size {
                1 => &[2, 3, 0, 1],
                2 => &[2, 1, 0],
                3 => &[0, 1],
                _ => unreachable!(),
            };
            choose(&self.bins, 0, order).expect("no legal placement after release")
        });
        self.bins[bin] += size as u8;
    }
}

fn visit(valid: &BTreeSet<[usize; 3]>, counts: [usize; 3], policies: &[Policy]) -> (usize, usize) {
    let [p, q, r] = counts;
    let offline = (q + r).max((p + 2 * q + 3 * r).div_ceil(3));
    let mut worst = 0;
    for (i, policy) in policies.iter().enumerate() {
        let peak = *policy.bins.iter().max().unwrap();
        assert!(peak <= 4);
        assert!(policy.bins.iter().filter(|&&b| b >= 2).count() <= offline);
        if i == q / 2 {
            assert!(matches!(policy.mode, Mode::Reserve(_)) && peak <= 3);
        }
        worst += usize::from(peak);
    }
    let mut paths = 0;
    for x in 1..=3 {
        let mut next = counts;
        next[x - 1] += 1;
        if valid.contains(&next) {
            let mut branch = policies.to_vec();
            for policy in &mut branch {
                policy.insert(counts, x);
            }
            let (descendants, cost) = visit(valid, next, &branch);
            paths += 1 + descendants;
            worst = worst.max(cost);
        }
    }
    (paths, worst)
}

pub(super) fn check() {
    for (m, expected) in (1..=7).zip([7, 50, 315, 1956, 12147, 75542, 470295]) {
        let policies: Vec<_> = (0..=m)
            .step_by(2)
            .map(|a| Policy {
                bins: vec![0; m],
                mode: Mode::Reserve(a),
            })
            .collect();
        let k = policies.len();
        let (paths, worst) = visit(&super::feasible(m), [0; 3], &policies);
        assert_eq!((paths, worst), (expected, 4 * k - 1));
        println!("thirds   bins={m} inputs={paths} worst={worst}/{}", 3 * k);
    }
}
