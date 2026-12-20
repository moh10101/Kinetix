use std::{collections::BTreeMap,hint::black_box,time::Instant};
type Cover = fn(&mut BTreeMap<usize,usize>,usize,usize)->(usize,bool);
fn measure(f: Cover, seq:&[usize])->u128 {
    let now=Instant::now();
    for _ in 0..8000 {
        let mut m=BTreeMap::new();
        for &v in black_box(seq) {black_box(f(&mut m,v,v+1));}
        black_box(m);
    }
    now.elapsed().as_nanos()
}
fn main(){
    for (name,seq) in [("forward",(0..64).collect::<Vec<_>>()),("reverse",(0..64).rev().collect()),("interleaved",(0..64).step_by(2).chain((1..64).step_by(2)).collect()),("repeat",(0..64).map(|x|x/2).collect())] {
        let mut a=vec![];
        for _ in 0..9 {a.push(measure(cover,&seq));}
        a.sort();
        println!("PROFILE {name} upstream median {} ns per 512000 requests",a[4]);
    }
}
