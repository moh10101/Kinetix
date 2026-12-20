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
    for mask in 0u32..4096 {
        let mut m=BTreeMap::new();
        for i in 0..12 {
            if mask & (1<<i)!=0 { cover(&mut m,i,i+1); }
        }
        for i in 0..12 { for j in i+1..=13 {
            let (mut a,mut b)=(m.clone(),m.clone());
            assert_eq!(cover(&mut a,i,j),candidate(&mut b,i,j));
            assert_eq!(a,b);
        }}
    }
    println!("PROFILE exhaustive check passed");
    for (name,seq) in [("forward",(0..64).collect::<Vec<_>>()),("reverse",(0..64).rev().collect()),("interleaved",(0..64).step_by(2).chain((1..64).step_by(2)).collect()),("repeat",(0..64).map(|x|x/2).collect())] {
        let mut a=vec![]; let mut b=vec![];
        for n in 0..15 {
            if n%2==0 {a.push(measure(cover,&seq)); b.push(measure(candidate,&seq));}
            else {b.push(measure(candidate,&seq)); a.push(measure(cover,&seq));}
        }
        b.sort();
        a.sort();
        println!("PROFILE {name} upstream {} candidate {} ns per 512000 requests",a[7],b[7]);
    }
}
