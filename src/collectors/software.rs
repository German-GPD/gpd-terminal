use serde::Serialize;
use std::{env, path::PathBuf};

#[derive(Debug, Serialize)]
pub struct ToolInfo { pub name:String, pub executable:String, pub available:bool }
const TOOLS:&[(&str,&str)]=&[
    ("Git","git"),("Rust compiler","rustc"),("Cargo","cargo"),("Python","python"),
    ("Python 3","python3"),("Node.js","node"),("npm","npm"),("Visual Studio Code","code"),("Docker","docker"),
];
pub fn collect()->Vec<ToolInfo> {
    let paths:Vec<PathBuf>=env::split_paths(&env::var_os("PATH").unwrap_or_default()).collect();
    TOOLS.iter().map(|(name,exe)| {
        let available=paths.iter().any(|dir| {
            if dir.join(exe).is_file() { return true; }
            #[cfg(windows)] { return ["exe","cmd","bat"].iter().any(|ext| dir.join(format!("{exe}.{ext}")).is_file()); }
            #[cfg(not(windows))] { false }
        });
        ToolInfo { name:(*name).into(), executable:(*exe).into(), available }
    }).collect()
}
