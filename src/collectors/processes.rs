use serde::Serialize;
use sysinfo::System;

#[derive(Debug, Serialize)]
pub struct ProcessInfo {
    pub pid:String, pub name:String, pub cpu_percent:f32, pub memory_bytes:u64, pub status:String,
}
pub fn collect() -> Vec<ProcessInfo> {
    let mut s=System::new_all();
    s.refresh_processes();
    let mut items:Vec<ProcessInfo>=s.processes().iter().map(|(pid,p)| ProcessInfo {
        pid:pid.to_string(), name:p.name().to_string_lossy().into_owned(),
        cpu_percent:p.cpu_usage(), memory_bytes:p.memory(), status:format!("{:?}",p.status()),
    }).collect();
    items.sort_by(|a,b| b.memory_bytes.cmp(&a.memory_bytes));
    items.truncate(12);
    items
}
