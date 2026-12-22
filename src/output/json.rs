use anyhow::Result;
use crate::collectors::Snapshot;
pub fn print(snapshot:&Snapshot)->Result<()> {
    println!("{}",serde_json::to_string_pretty(snapshot)?);
    Ok(())
}
