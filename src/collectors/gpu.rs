use serde::Serialize;
use std::process::Command;

#[derive(Debug, Serialize)]
pub struct GpuInfo { pub adapters:Vec<GpuAdapter>, pub detection_method:String, pub note:Option<String> }
#[derive(Debug, Serialize)]
pub struct GpuAdapter {
    pub name:String, pub memory_total_mib:Option<u64>, pub memory_used_mib:Option<u64>,
    pub utilization_percent:Option<u64>,
}
pub fn collect() -> GpuInfo {
    // Optional NVIDIA provider; GPD never installs or changes vendor drivers.
    if let Ok(out)=Command::new("nvidia-smi")
        .args(["--query-gpu=name,memory.total,memory.used,utilization.gpu","--format=csv,noheader,nounits"]).output() {
        if out.status.success() {
            let text=String::from_utf8_lossy(&out.stdout);
            let adapters:Vec<GpuAdapter>=text.lines().filter_map(|line| {
                let mut f=line.split(',').map(str::trim);
                let name=f.next()?.to_owned();
                let parse=|v:Option<&str>| v.and_then(|x| x.parse().ok());
                Some(GpuAdapter { name, memory_total_mib:parse(f.next()),
                    memory_used_mib:parse(f.next()), utilization_percent:parse(f.next()) })
            }).collect();
            if !adapters.is_empty() {
                return GpuInfo { adapters, detection_method:"nvidia-smi".into(), note:None };
            }
        }
    }
    GpuInfo { adapters:vec![], detection_method:"unavailable".into(),
        note:Some("No supported GPU telemetry provider was found yet.".into()) }
}
