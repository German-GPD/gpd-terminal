pub mod cli;
pub mod collectors;
mod output;

use anyhow::Result;
use clap::Parser;
use cli::Cli;
use collectors::{collect, CollectOptions};

fn main() {
    if let Err(error) = run() {
        eprintln!("gpd-info: {error:#}");
        std::process::exit(1);
    }
}

fn run() -> Result<()> {
    let cli = Cli::parse();
    let options = CollectOptions::from(&cli);
    let snapshot = collect(&options);
    if cli.json { output::json::print(&snapshot)?; }
    else { output::terminal::print(&snapshot); }
    Ok(())
}
