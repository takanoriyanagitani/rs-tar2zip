use std::process::ExitCode;

use std::io;

use rs_tar2zip::stdin2file;

fn env_val_by_key(key: &'static str) -> impl FnMut() -> Result<String, io::Error> {
    move || {
        std::env::var(key)
            .map_err(|e| format!("env var {key} missing: {e}"))
            .map_err(io::Error::other)
    }
}

fn env2out_zname() -> Result<String, io::Error> {
    env_val_by_key("ENV_OUT_ZIPNAME")()
}

fn sub() -> Result<(), io::Error> {
    let zname: String = env2out_zname()?;
    stdin2file(&zname)?;
    Ok(())
}

fn main() -> ExitCode {
    sub().map(|_| ExitCode::SUCCESS).unwrap_or_else(|e| {
        eprintln!("{e}");
        ExitCode::FAILURE
    })
}
