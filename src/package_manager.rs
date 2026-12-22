use anyhow::{bail, Context, Result};
use std::{env, process::{Command, ExitStatus}};

#[derive(Debug, Clone, Copy)]
pub enum PackageAction { Install, Remove, Search, List, Update, Upgrade }

#[derive(Debug, Clone)]
struct Manager { name: &'static str, executable: &'static str }

fn executable_exists(name: &str) -> bool {
    let path = env::var_os("PATH").unwrap_or_default();
    for directory in env::split_paths(&path) {
        if directory.join(name).is_file() { return true; }
        #[cfg(windows)]
        {
            let extensions = env::var_os("PATHEXT").unwrap_or_else(|| ".EXE;.CMD;.BAT".into());
            for extension in extensions.to_string_lossy().split(';') {
                if directory.join(format!("{name}{extension}")).is_file() { return true; }
            }
        }
    }
    false
}

fn linux_id() -> String {
    let contents=std::fs::read_to_string("/etc/os-release").unwrap_or_default();
    contents.lines().find_map(|line| line.strip_prefix("ID="))
        .map(|value| value.trim_matches('"').to_ascii_lowercase()).unwrap_or_default()
}

fn detect() -> Vec<Manager> {
    let mut found=Vec::new();
    #[cfg(target_os="windows")]
    {
        for (name,exe) in [("WinGet","winget"),("Chocolatey","choco"),("Scoop","scoop")] {
            if executable_exists(exe) { found.push(Manager{name,executable:exe}); }
        }
    }
    #[cfg(target_os="macos")]
    {
        if executable_exists("brew") { found.push(Manager{name:"Homebrew",executable:"brew"}); }
    }
    #[cfg(target_os="linux")]
    {
        let id=linux_id();
        let preferred: &[(&str,&str)] = match id.as_str() {
            "fedora" | "rhel" | "centos" | "rocky" | "almalinux" => &[("DNF","dnf"),("YUM","yum")],
            "ubuntu" | "debian" | "linuxmint" | "pop" | "elementary" => &[("APT","apt")],
            "arch" | "manjaro" | "endeavouros" => &[("Pacman","pacman")],
            "opensuse" | "opensuse-leap" | "opensuse-tumbleweed" | "sles" => &[("Zypper","zypper")],
            "alpine" => &[("APK","apk")],
            _ => &[],
        };
        let fallback = [("DNF","dnf"),("APT","apt"),("Pacman","pacman"),
            ("Zypper","zypper"),("APK","apk"),("YUM","yum")];
        for &(name,exe) in preferred.iter().chain(fallback.iter()) {
            if executable_exists(exe) && !found.iter().any(|m: &Manager| m.executable==exe) {
                found.push(Manager{name,executable:exe});
            }
        }
    }
    found
}

fn arguments(manager: &Manager, action: PackageAction, packages: &[String]) -> Vec<String> {
    let mut args: Vec<String>=Vec::new();
    match manager.executable {
        "apt" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("remove".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.extend(["list".into(),"--installed".into()]),
            PackageAction::Update => args.push("update".into()),
            PackageAction::Upgrade => args.push("upgrade".into()),
        },
        "dnf" | "yum" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("remove".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.extend(["list".into(),"installed".into()]),
            PackageAction::Update => args.push("makecache".into()),
            PackageAction::Upgrade => args.push("upgrade".into()),
        },
        "pacman" => match action {
            PackageAction::Install => { args.push("-S".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("-R".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("-Ss".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.push("-Q".into()),
            PackageAction::Update => args.push("-Syu".into()),
            PackageAction::Upgrade => args.push("-Syu".into()),
        },
        "zypper" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("remove".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.extend(["packages".into(),"--installed-only".into()]),
            PackageAction::Update => args.push("refresh".into()),
            PackageAction::Upgrade => args.push("update".into()),
        },
        "apk" => match action {
            PackageAction::Install => { args.push("add".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("del".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.push("info".into()),
            PackageAction::Update => args.push("update".into()),
            PackageAction::Upgrade => args.push("upgrade".into()),
        },
        "winget" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("uninstall".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.push("list".into()),
            PackageAction::Update => args.extend(["source".into(),"update".into()]),
            PackageAction::Upgrade => args.extend(["upgrade".into(),"--all".into()]),
        },
        "choco" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("uninstall".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.push("list".into()),
            PackageAction::Update => args.push("outdated".into()),
            PackageAction::Upgrade => { args.push("upgrade".into()); args.push("all".into()); }
        },
        "scoop" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("uninstall".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.push("list".into()),
            PackageAction::Update => args.push("update".into()),
            PackageAction::Upgrade => { args.push("update".into()); args.push("*".into()); }
        },
        "brew" => match action {
            PackageAction::Install => { args.push("install".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Remove => { args.push("uninstall".into()); args.extend(packages.iter().cloned()); }
            PackageAction::Search => { args.push("search".into()); args.extend(packages.iter().cloned()); }
            PackageAction::List => args.extend(["list".into(),"--installed".into()]),
            PackageAction::Update => args.push("update".into()),
            PackageAction::Upgrade => args.push("upgrade".into()),
        },
        _ => {}
    }
    args
}

fn action_name(action: PackageAction) -> &'static str {
    match action {
        PackageAction::Install=>"install", PackageAction::Remove=>"remove",
        PackageAction::Search=>"search", PackageAction::List=>"list",
        PackageAction::Update=>"update", PackageAction::Upgrade=>"upgrade",
    }
}

pub fn show_detected() {
    let managers=detect();
    if managers.is_empty() {
        println!("No supported package manager detected on this system.");
        return;
    }
    println!("GPD package manager detection:");
    for manager in managers {
        println!("  {} ({})",manager.name,manager.executable);
    }
}

pub fn run(action: PackageAction, packages: &[String]) -> Result<()> {
    if matches!(action,PackageAction::Install|PackageAction::Remove|PackageAction::Search) && packages.is_empty() {
        bail!("provide at least one package name");
    }
    let manager=detect().into_iter().next()
        .context("No supported package manager found. Run 'gpd packages' to inspect supported managers.")?;
    let args=arguments(&manager,action,packages);
    println!("GPD → {} {}",manager.executable,args.join(" "));
    let executable = if manager.executable=="apt" && matches!(action,PackageAction::Search) { "apt-cache" } else { manager.executable };
    let status=Command::new(executable).args(&args).status()
        .with_context(||format!("Could not start {executable}"))?;
    if !status.success() {
        #[cfg(target_os="linux")]
        if matches!(action,PackageAction::Install|PackageAction::Remove|PackageAction::Update|PackageAction::Upgrade) {
            let package_text=packages.join(" ");
            let suffix=if package_text.is_empty(){String::new()}else{format!(" {package_text}")};
            eprintln!("If administrator privileges are required, retry: sudo gpd {}{}",
                action_name(action),suffix);
        }
        #[cfg(target_os="windows")]
        if manager.executable=="choco" { eprintln!("Chocolatey may require an elevated terminal."); }
        bail!("{executable} exited with status {status}");
    }
    Ok(())
}

fn report_status(status: ExitStatus, manager: &Manager) -> Result<()> {
    if status.success() { return Ok(()); }
    #[cfg(target_os="linux")]
    {
        eprintln!("If this operation requires administrator privileges, retry with: sudo gpd <command> ...");
    }
    #[cfg(target_os="windows")]
    if manager.executable=="choco" {
        eprintln!("Chocolatey may require an elevated terminal.");
    }
    #[cfg(not(target_os="windows"))]
    let _ = manager;
    bail!("{} exited with status {}",manager.executable,status)
}
