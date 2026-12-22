use serde::Serialize;
use sysinfo::Disks;

#[derive(Debug, Serialize)]
pub struct DiskInfo {
    pub name:String, pub mount_point:String, pub file_system:String,
    pub total_bytes:u64, pub available_bytes:u64,
}
pub fn collect() -> Vec<DiskInfo> {
    let disks=Disks::new_with_refreshed_list();
    disks.list().iter().map(|d| DiskInfo {
        name:d.name().to_string_lossy().into_owned(),
        mount_point:d.mount_point().display().to_string(),
        file_system:d.file_system().to_string_lossy().into_owned(),
        total_bytes:d.total_space(), available_bytes:d.available_space(),
    }).collect()
}
