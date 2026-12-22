use serde::Serialize;
use sysinfo::Networks;

#[derive(Debug, Serialize)]
pub struct NetworkInfo { pub name:String, pub received_bytes:u64, pub transmitted_bytes:u64 }
pub fn collect() -> Vec<NetworkInfo> {
    let networks=Networks::new_with_refreshed_list();
    networks.iter().map(|(name,data)| NetworkInfo {
        name:name.clone(), received_bytes:data.received(), transmitted_bytes:data.transmitted(),
    }).collect()
}
