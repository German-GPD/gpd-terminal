use anyhow::Result;
use clap::{Args, Parser, Subcommand};
use gpd_terminal::{
    collectors::{collect, CollectOptions},
    output,
    package_manager::{self, PackageAction},
};

#[derive(Debug, Parser)]
#[command(name="gpd", version, about="GPD Terminal — cross-platform system and package manager CLI")]
struct Cli {
    #[command(subcommand)]
    command: Option<Commands>,
}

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
struct PackageArgs {
    /// Package name or package identifier
    #[arg(required=true, num_args=1..)]
    packages: Vec<String>,
}

fn main() {
    if let Err(error) = run() {
        eprintln!("gpd: {error:#}");
        std::process::exit(1);
    }
}

fn run() -> Result<()> {
    match Cli::parse().command.unwrap_or_else(|| Commands::Info(InfoArgs::default())) {
        Commands::Info(args) => {
            let any = args.system || args.cpu || args.gpu || args.memory || args.storage
                || args.network || args.software || args.git || args.processes;
            let options = if !any {
                CollectOptions { system:true, cpu:true, gpu:true, memory:true, storage:true,
                    network:true, software:true, git:true, processes:true }
            } else {
                CollectOptions { system:args.system, cpu:args.cpu, gpu:args.gpu, memory:args.memory,
                    storage:args.storage, network:args.network, software:args.software,
                    git:args.git, processes:args.processes }
            };
            let snapshot=collect(&options);
            if args.json { output::json::print(&snapshot)?; }
            else { output::terminal::print(&snapshot); }
        }
        Commands::Packages => package_manager::show_detected(),
        Commands::Install(args) => package_manager::run(PackageAction::Install, &args.packages)?,
        Commands::Remove(args) => package_manager::run(PackageAction::Remove, &args.packages)?,
        Commands::Search(args) => package_manager::run(PackageAction::Search, &args.packages)?,
        Commands::List => package_manager::run(PackageAction::List, &[])?,
        Commands::Update => package_manager::run(PackageAction::Update, &[])?,
        Commands::Upgrade => package_manager::run(PackageAction::Upgrade, &[])?,
    }
    Ok(())
}
