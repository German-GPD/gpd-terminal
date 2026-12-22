use clap::Parser;

#[derive(Debug, Parser)]
#[command(name = "gpd-info", version, about = "A cross-platform system overview from German-GPD")]
pub struct Cli {
    #[arg(long, help = "Show operating system and device information")]
    pub system: bool,
    #[arg(long, help = "Show processor information")]
    pub cpu: bool,
    #[arg(long, help = "Show graphics adapters")]
    pub gpu: bool,
    #[arg(long, help = "Show memory usage")]
    pub memory: bool,
    #[arg(long, help = "Show mounted storage devices")]
    pub storage: bool,
    #[arg(long, help = "Show network interfaces and traffic counters")]
    pub network: bool,
    #[arg(long, help = "Show installed developer tools")]
    pub software: bool,
    #[arg(long, help = "Show Git repository status")]
    pub git: bool,
    #[arg(long, help = "Show running processes")]
    pub processes: bool,
    #[arg(long, help = "Output machine-readable JSON")]
    pub json: bool,
}
