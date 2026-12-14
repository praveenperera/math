mod quarters;
mod thirds;

use std::collections::BTreeSet;

// generate feasible multisets independently by filling one offline bin at a time
fn feasible<const G: usize>(bins: usize) -> BTreeSet<[usize; G]> {
    fn fill<const G: usize>(set: &mut BTreeSet<[usize; G]>, counts: [usize; G], room: usize) {
        set.insert(counts);
        for x in 1..=room {
            let mut more = counts;
            more[x - 1] += 1;
            fill(set, more, room - x);
        }
    }
    let mut set = BTreeSet::from([[0; G]]);
    for _ in 0..bins {
        let mut next = BTreeSet::new();
        for counts in set {
            fill(&mut next, counts, G);
        }
        set = next;
    }
    set
}

fn main() {
    quarters::check();
    thirds::check();
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_orders() {
        main();
    }

    #[test]
    fn volume_alone_is_insufficient() {
        let valid = feasible::<4>(3);
        assert!(valid.contains(&[0, 2, 0, 2]));
        assert!(!valid.contains(&[0, 0, 4, 0]));
    }
}
