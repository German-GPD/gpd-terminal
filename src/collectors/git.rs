use serde::Serialize;
use std::process::Command;

#[derive(Debug, Serialize)]
pub struct GitInfo {
    pub available:bool, pub is_repository:bool, pub branch:Option<String>,
    pub status:Option<String>, pub last_commit:Option<String>,
}
fn git(args:&[&str])->Option<String> {
    let out=Command::new("git").args(args).output().ok()?;
    if !out.status.success() { return None; }
    Some(String::from_utf8_lossy(&out.stdout).trim().to_owned())
}
pub fn collect()->GitInfo {
    let available=Command::new("git").arg("--version").output().map(|o|o.status.success()).unwrap_or(false);
    if !available { return GitInfo {available:false,is_repository:false,branch:None,status:None,last_commit:None}; }
    let branch=git(&["branch","--show-current"]);
    let status=git(&["status","--short"]);
    let last_commit=git(&["log","-1","--pretty=format:%h %s"]);
    GitInfo {available:true,is_repository:branch.is_some()||status.is_some()||last_commit.is_some(),branch,status,last_commit}
}
