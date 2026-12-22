use serde::Serialize;
use sysinfo::System;

#[derive(Debug, Serialize)]
pub struct CpuInfo {
    pub name: String, pub logical_cores: usize, pub usage_percent: f32, pub frequency_mhz: u64,
}
pub fn collect() -> CpuInfo {
    let mut s=System::new();
    s.refresh_cpu();
    let cpus=s.cpus();
    let first=cpus.first();
    CpuInfo {
        name:first.map(|c| c.brand().to_owned()).unwrap_or_else(|| "Unknown CPU".into()),
        logical_cores:cpus.len(), usage_percent:s.global_cpu_info().cpu_usage(),
        frequency_mhz:first.map(|c| c.frequency()).unwrap_or(0),
    }
}
