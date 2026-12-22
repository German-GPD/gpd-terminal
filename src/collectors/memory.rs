use serde::Serialize;
use sysinfo::System;

#[derive(Debug, Serialize)]
pub struct MemoryInfo {
    pub total_bytes:u64, pub used_bytes:u64, pub available_bytes:u64, pub usage_percent:f64,
}
pub fn collect() -> MemoryInfo {
    let mut s=System::new();
    s.refresh_memory();
    let total=s.total_memory();
    let used=s.used_memory();
    MemoryInfo { total_bytes:total, used_bytes:used, available_bytes:total.saturating_sub(used),
        usage_percent:if total==0 {0.0} else {used as f64*100.0/total as f64} }
}
