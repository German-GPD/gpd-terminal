pub mod cpu;
pub mod git;
pub mod gpu;
pub mod memory;
pub mod network;
pub mod processes;
pub mod software;
pub mod storage;
pub mod system;

use serde::Serialize;

#[derive(Debug, Default)]
pub struct CollectOptions {
    pub system: bool, pub cpu: bool, pub gpu: bool, pub memory: bool,
    pub storage: bool, pub network: bool, pub software: bool, pub git: bool, pub processes: bool,
}

impl From<&crate::cli::Cli> for CollectOptions {
    fn from(cli: &crate::cli::Cli) -> Self {
        let any = cli.system || cli.cpu || cli.gpu || cli.memory || cli.storage
            || cli.network || cli.software || cli.git || cli.processes;
        if !any {
            return Self { system:true, cpu:true, gpu:true, memory:true, storage:true,
                network:true, software:true, git:true, processes:true };
        }
        Self { system:cli.system, cpu:cli.cpu, gpu:cli.gpu, memory:cli.memory,
            storage:cli.storage, network:cli.network, software:cli.software,
            git:cli.git, processes:cli.processes }
    }
}

#[derive(Debug, Default, Serialize)]
pub struct Snapshot {
    #[serde(skip_serializing_if="Option::is_none")] pub system: Option<system::SystemInfo>,
    #[serde(skip_serializing_if="Option::is_none")] pub cpu: Option<cpu::CpuInfo>,
    #[serde(skip_serializing_if="Option::is_none")] pub gpu: Option<gpu::GpuInfo>,
    #[serde(skip_serializing_if="Option::is_none")] pub memory: Option<memory::MemoryInfo>,
    #[serde(skip_serializing_if="Option::is_none")] pub storage: Option<Vec<storage::DiskInfo>>,
    #[serde(skip_serializing_if="Option::is_none")] pub network: Option<Vec<network::NetworkInfo>>,
    #[serde(skip_serializing_if="Option::is_none")] pub software: Option<Vec<software::ToolInfo>>,
    #[serde(skip_serializing_if="Option::is_none")] pub git: Option<git::GitInfo>,
    #[serde(skip_serializing_if="Option::is_none")] pub processes: Option<Vec<processes::ProcessInfo>>,
}

pub fn collect(o: &CollectOptions) -> Snapshot {
    let mut s = Snapshot::default();
    if o.system { s.system=Some(system::collect()); }
    if o.cpu { s.cpu=Some(cpu::collect()); }
    if o.gpu { s.gpu=Some(gpu::collect()); }
    if o.memory { s.memory=Some(memory::collect()); }
    if o.storage { s.storage=Some(storage::collect()); }
    if o.network { s.network=Some(network::collect()); }
    if o.software { s.software=Some(software::collect()); }
    if o.git { s.git=Some(git::collect()); }
    if o.processes { s.processes=Some(processes::collect()); }
    s
}
