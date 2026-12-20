// SPDX-License-Identifier: GPL-3.0-or-later
mod fast_hash;
use std::{collections::HashMap, sync::{Arc, Mutex}, hint::black_box, time::Instant, hash::BuildHasher};
type Key = [u8;32];
fn run<H:BuildHasher+Default>(keys:&[Key], mask:usize)->u128{
 let map = Mutex::new(HashMap::<Key,Arc<usize>,H>::default());
 let start=Instant::now();
 for i in 0..524288 {
    let idx=(i*317)&mask;
    let value = {
      let mut m=map.lock().unwrap();
      Arc::clone(m.entry(black_box(keys[idx])).or_insert_with(||Arc::new(idx)))
    };
    assert_eq!(*value,idx);
 }
 assert_eq!(map.into_inner().unwrap().len(),mask+1);
 start.elapsed().as_nanos()
}
fn main(){
 let mut s=42u64;
 let keys:Vec<Key>=(0..32768).map(|_|std::array::from_fn(|_|{s^=s<<13;s^=s>>7;s^=s<<17;s as u8})).collect();
 for n in [256,8192,32768] {
  let a=||run::<std::collections::hash_map::RandomState>(&keys,n-1);
  let b=||run::<std::hash::BuildHasherDefault<fast_hash::FastHasher<0>>>(&keys,n-1);
  let mut x=vec![];let mut y=vec![];
  for i in 0..15 {if i%2==0{x.push(a());y.push(b())}else{y.push(b());x.push(a())}}
  x.sort();y.sort();
  println!("LOOKUPS keys={n} median_ns stock={} pengvin={}",x[7],y[7]);
  assert!(y[7]<x[7],"no improvement in this workload");
 }
}