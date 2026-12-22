use anyhow::Result;
use clap::{Args, Parser, Subcommand};
use gpd_terminal::{collectors::{collect, CollectOptions}, output, package_manager::{self, PackageAction}};

#[derive(Debug, Parser)]
#[command(name="gpd", version, about="GPD Terminal — cross-platform system and package manager CLI")]
struct Cli { #[command(subcommand)] command: Option<Commands> }

#[derive(Debug, Subcommand)]
enum Commands {
    /// Show system information
    Info(InfoArgs),
    /// Detect available package managers
    Packages,
    /// Install one or more packages
    Install(PackageArgs),
    /// Remove one or more packages
    Remove(PackageArgs),
    /// Search for packages
    Search(PackageArgs),
    /// List installed packages
    List,
    /// Refresh package manager metadata
    Update,
    /// Upgrade installed packages
    Upgrade,
}

#[derive(Debug, Args, Default)]
struct InfoArgs {
    #[arg(long)] system: bool,
    #[arg(long)] cpu: bool,
    #[arg(long)] gpu: bool,
    #[arg(long)] memory: bool,
    #[arg(long)] storage: bool,
    #[arg(long)] network: bool,
    #[arg(long)] software: bool,
    #[arg(long)] git: bool,
    #[arg(long)] processes: bool,
    #[arg(long)] json: bool,
}
#[derive(Debug, Args)]
struct PackageArgs { #[arg(required=true, num_args=1..)] packages: Vec<String> }

fn main() {
    if let Err(error)=run() { eprintln!("gpd: {error:#}"); std::process::exit(1); }
}
fn run()->Result<()> {
    match Cli::parse().command.unwrap_or_else(||Commands::Info(InfoArgs::default())) {
        Commands::Info(a)=>{
            let any=a.system||a.cpu||a.gpu||a.memory||a.storage||a.network||a.software||a.git||a.processes;
            let o=if !any { CollectOptions{system:true,cpu:true,gpu:true,memory:true,storage:true,network:true,software:true,git:true,processes:true} }
            else { CollectOptions{system:a.system,cpu:a.cpu,gpu:a.gpu,memory:a.memory,storage:a.storage,network:a.network,software:a.software,git:a.git,processes:a.processes} };
            let snapshot=collect(&o);
            if a.json {output::json::print(&snapshot)?;} else {output::terminal::print(&snapshot);}
        }
        Commands::Packages=>package_manager::show_detected(),
        Commands::Install(a)=>package_manager::run(PackageAction::Install,&a.packages)?,
        Commands::Remove(a)=>package_manager::run(PackageAction::Remove,&a.packages)?,
        Commands::Search(a)=>package_manager::run(PackageAction::Search,&a.packages)?,
        Commands::List=>package_manager::run(PackageAction::List,&[])?,
        Commands::Update=>package_manager::run(PackageAction::Update,&[])?,
        Commands::Upgrade=>package_manager::run(PackageAction::Upgrade,&[])?,
    }
    Ok(())
}
