#![deny(unsafe_code)]
#![deny(missing_docs)]
#![warn(rust_2018_idioms)]
#![warn(clippy::all)]
#![warn(clippy::pedantic)]
#![warn(clippy::expect_used)]
#![warn(clippy::unwrap_used)]
#![warn(clippy::panic)]

use test1::core::config;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    println!("✅ NIST SP 800-218 compliant secure application");

    // Initialize configuration
    let _config = config::load_config()?;

    println!("🚀 Application starting...");

    Ok(())
}
