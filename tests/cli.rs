use clap::Parser;
use gpd_terminal::cli::Cli;
use gpd_terminal::collectors::CollectOptions;

#[test]
fn no_section_flags_selects_full_snapshot() {
    let cli = Cli::try_parse_from(["gpd-info"]).expect("CLI should parse");
    let options = CollectOptions::from(&cli);
    assert!(options.system && options.cpu && options.gpu && options.memory);
    assert!(options.storage && options.network && options.software && options.git && options.processes);
}

#[test]
fn explicit_section_flags_select_only_requested_sections() {
    let cli = Cli::try_parse_from(["gpd-info", "--cpu", "--memory"]).expect("CLI should parse");
    let options = CollectOptions::from(&cli);
    assert!(options.cpu && options.memory);
    assert!(!options.system && !options.gpu && !options.storage);
    assert!(!options.network && !options.software && !options.git && !options.processes);
}
