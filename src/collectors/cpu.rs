use serde::Serialize;
use sysinfo::System;

#[derive(Debug, Serialize)]
pub struct CpuInfo {
    pub name: String,
    pub logical_cores: usize,
    pub usage_percent: f32,
    pub frequency_mhz: u64,
}

pub fn collect() -> CpuInfo {
    let mut system = System::new_all();
    system.refresh_cpu();
    std::thread::sleep(sysinfo::MINIMUM_CPU_UPDATE_INTERVAL);
    system.refresh_cpu();

    let cpus = system.cpus();
    let first = cpus.first();

    CpuInfo {
        name: first.map(|cpu| cpu.brand().to_owned()).unwrap_or_else(|| "Unknown CPU".into()),
        logical_cores: cpus.len(),
        usage_percent: system.global_cpu_info().cpu_usage(),
        frequency_mhz: first.map(|cpu| cpu.frequency()).unwrap_or(0),
    }
}
