use crate::collectors::Snapshot;
use owo_colors::OwoColorize;
use std::io::IsTerminal;

fn head(s:&str,color:bool)->String { if color {format!("{}",s.cyan().bold())} else {s.into()} }
fn dim(s:&str,color:bool)->String { if color {format!("{}",s.dimmed())} else {s.into()} }
fn bytes(v:u64)->String {
    let units=["B","KB","MB","GB","TB"]; let mut n=v as f64; let mut i=0;
    while n>=1024.0 && i<units.len()-1 {n/=1024.0;i+=1;}
    format!("{n:.1} {}",units[i])
}
pub fn print(s:&Snapshot) {
    let color=std::io::stdout().is_terminal() && std::env::var_os("NO_COLOR").is_none();
    println!();
    if let Some(v)=&s.system {
        println!("{}",head("  GPD TERMINAL / SYSTEM",color));
        println!("  {} {}",dim("OS          ",color),v.os.as_deref().unwrap_or("Unknown"));
        println!("  {} {}",dim("VERSION     ",color),v.os_version.as_deref().unwrap_or("Unknown"));
        println!("  {} {}",dim("KERNEL      ",color),v.kernel.as_deref().unwrap_or("Unknown"));
        println!("  {} {}",dim("HOST        ",color),v.hostname.as_deref().unwrap_or("Unknown"));
        println!("  {} {}",dim("USER        ",color),v.username.as_deref().unwrap_or("Unknown"));
        println!("  {} {}",dim("ARCH        ",color),v.architecture);
        println!("  {} {}s",dim("UPTIME      ",color),v.uptime_seconds); println!();
    }
    if let Some(v)=&s.cpu {
        println!("{}",head("  CPU",color));
        println!("  {} {}",dim("MODEL       ",color),v.name);
        println!("  {} {}",dim("CORES       ",color),v.logical_cores);
        println!("  {} {:.1}%",dim("USAGE       ",color),v.usage_percent);
        println!("  {} {} MHz",dim("FREQUENCY   ",color),v.frequency_mhz); println!();
    }
    if let Some(v)=&s.gpu {
        println!("{}",head("  GPU",color));
        if v.adapters.is_empty() {println!("  {}",v.note.as_deref().unwrap_or("No telemetry available."));}
        for a in &v.adapters {
            println!("  {}",a.name);
            if let (Some(u),Some(t))=(a.memory_used_mib,a.memory_total_mib) {println!("  VRAM        {} / {} MiB",u,t);}
            if let Some(u)=a.utilization_percent {println!("  UTILIZATION {}%",u);}
        } println!();
    }
    if let Some(v)=&s.memory {
        println!("{}",head("  MEMORY",color));
        println!("  RAM         {} / {} ({:.1}%)",bytes(v.used_bytes),bytes(v.total_bytes),v.usage_percent);
        println!("  AVAILABLE   {}",bytes(v.available_bytes)); println!();
    }
    if let Some(v)=&s.storage {
        println!("{}",head("  STORAGE",color));
        if v.is_empty(){println!("  No mounted disks detected.");}
        for d in v {
            let used=d.total_bytes.saturating_sub(d.available_bytes);
            let pct=if d.total_bytes==0 {0.0}else{used as f64*100.0/d.total_bytes as f64};
            println!("  {}  {} / {} ({:.1}%)",d.mount_point,bytes(used),bytes(d.total_bytes),pct);
            println!("    {} · {}",d.name,d.file_system);
        } println!();
    }
    if let Some(v)=&s.network {
        println!("{}",head("  NETWORK",color));
        if v.is_empty(){println!("  No network interfaces detected.");}
        for n in v {println!("  {}  ↓ {}  ↑ {}",n.name,bytes(n.received_bytes),bytes(n.transmitted_bytes));}
        println!();
    }
    if let Some(v)=&s.software {
        println!("{}",head("  DEVELOPER TOOLS",color));
        for t in v {println!("  {:<22} {}",t.name,if t.available{"available"}else{"not found"});}
        println!();
    }
    if let Some(v)=&s.git {
        println!("{}",head("  GIT",color));
        if !v.available {println!("  Git is not installed or not available in PATH.");}
        else if !v.is_repository {println!("  Current directory is not a Git repository.");}
        else {
            println!("  BRANCH      {}",v.branch.as_deref().unwrap_or("detached / unknown"));
            println!("  CHANGES     {}",v.status.as_deref().filter(|x|!x.is_empty()).unwrap_or("clean"));
            if let Some(c)=&v.last_commit {println!("  LAST COMMIT {c}");}
        } println!();
    }
    if let Some(v)=&s.processes {
        println!("{}",head("  TOP PROCESSES BY MEMORY",color));
        for p in v {println!("  {:<24} {:>8}  {:>5.1}% CPU",p.name,bytes(p.memory_bytes),p.cpu_percent);}
        println!();
    }
    println!("{}",dim("  GPD Terminal · data collected locally on request",color));
}
