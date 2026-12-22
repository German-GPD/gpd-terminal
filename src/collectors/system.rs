use serde::Serialize;
use sysinfo::System;

#[derive(Debug, Serialize)]
pub struct SystemInfo {
    pub os: Option<String>, pub os_version: Option<String>, pub kernel: Option<String>,
    pub hostname: Option<String>, pub username: Option<String>, pub architecture: String,
    pub uptime_seconds: u64,
}

pub fn collect() -> SystemInfo {
    SystemInfo {
        os:System::name(), os_version:System::os_version(), kernel:System::kernel_version(),
        hostname:System::host_name(),
        username:std::env::var("USERNAME").or_else(|_| std::env::var("USER")).ok(),
        architecture:std::env::consts::ARCH.to_owned(), uptime_seconds:System::uptime(),
    }
}
