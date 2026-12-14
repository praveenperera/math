//! Evaluate Theorem 1 for the thirteen-process policy comparison
use num::{BigInt, BigRational, One, Zero};

fn main() {
    let mut mass = BigRational::new(BigInt::one(), BigInt::one() << 12);
    let mut probability = BigRational::zero();
    for tails in 0..26 {
        // the next negative binomial mass follows from the ratio of adjacent coefficients
        probability += &mass * BigInt::from(26 - tails);
        mass *= BigRational::new((12 + tails).into(), (2 * (tails + 1)).into());
    }
    probability /= BigInt::from(52);
    assert_eq!(
        probability,
        BigRational::new(60_220_707_505_u64.into(), 223_338_299_392_u64.into())
    );
    println!("{probability}");
}
