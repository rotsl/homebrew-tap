// SPDX-License-Identifier: Apache-2.0

#[allow(dead_code)]
mod release;

use flate2::read::GzDecoder;
use sha2::{Digest, Sha256};
use std::collections::HashSet;
use std::error::Error;
use std::fs::{self, File};
use std::io::{self, Read};
use std::os::unix::fs::PermissionsExt;
use std::os::unix::process::CommandExt;
use std::path::{Component, Path, PathBuf};
use std::process::Command;

type Result<T> = std::result::Result<T, Box<dyn Error>>;

const VERSION: &str = env!("CARGO_PKG_VERSION");

const REPOSITORY: &str = "https://github.com/rotsl/homebrew-tap";

fn platform() -> Result<(&'static str, &'static str, &'static str)> {
    match (std::env::consts::OS, std::env::consts::ARCH) {
        ("macos", "aarch64") => Ok((
            "darwin-arm64",
            release::MACOS_ARM64_ARCHIVE,
            release::MACOS_ARM64_BINARY,
        )),
        ("linux", "x86_64") => Ok((
            "linux-x86_64",
            release::LINUX_X86_64_ARCHIVE,
            release::LINUX_X86_64_BINARY,
        )),
        _ => Err("Unsupported noCUDA platform".into()),
    }
}

fn hash_file(path: &Path) -> Result<String> {
    let mut file = File::open(path)?;
    let mut hash = Sha256::new();
    let mut buffer = [0u8; 65536];

    loop {
        let count = file.read(&mut buffer)?;
        if count == 0 {
            break;
        }
        hash.update(&buffer[..count]);
    }

    Ok(format!("{:x}", hash.finalize()))
}

fn valid_install(path: &Path, expected: &str) -> bool {
    let binary = path.join("bin/nocuda");

    let valid_binary = fs::symlink_metadata(&binary)
        .map(|m| m.is_file() && !m.file_type().is_symlink())
        .unwrap_or(false)
        && hash_file(&binary).map(|h| h == expected).unwrap_or(false);

    valid_binary
        && path.join("LICENSE").is_file()
        && path.join("NOTICE").is_file()
        && path.join("THIRD_PARTY_NOTICES.md").is_file()
        && path.join("third-party").is_dir()
}

fn cache_directory() -> Result<PathBuf> {
    let home = std::env::var_os("HOME").ok_or("HOME is not configured")?;

    let home = PathBuf::from(home);

    if !home.is_absolute() {
        return Err("HOME must be an absolute path".into());
    }

    let path = home.join(".cache/nocuda");
    fs::create_dir_all(&path)?;

    let metadata = fs::symlink_metadata(&path)?;

    if !metadata.is_dir() || metadata.file_type().is_symlink() {
        return Err("Unsafe noCUDA cache directory".into());
    }

    fs::set_permissions(&path, fs::Permissions::from_mode(0o700))?;

    Ok(path)
}

fn unpack(archive: &Path, destination: &Path, root: &str) -> Result<()> {
    let decoder = GzDecoder::new(File::open(archive)?);
    let mut archive = tar::Archive::new(decoder);
    let mut seen = HashSet::new();
    let mut total = 0u64;

    for item in archive.entries()? {
        let mut entry = item?;
        let path = entry.path()?.into_owned();

        let mut components = path.components();

        match components.next() {
            Some(Component::Normal(name)) if name == std::ffi::OsStr::new(root) => {}
            _ => return Err("Unexpected archive root".into()),
        }

        let mut relative = PathBuf::new();

        for component in components {
            match component {
                Component::Normal(name) => relative.push(name),
                _ => return Err("Unsafe archive path".into()),
            }
        }

        let kind = entry.header().entry_type();

        if !kind.is_file() && !kind.is_dir() {
            return Err("Unsupported archive entry type".into());
        }

        if relative.as_os_str().is_empty() {
            if kind.is_dir() {
                continue;
            }
            return Err("Invalid archive root entry".into());
        }

        if !seen.insert(relative.clone()) {
            return Err("Duplicate archive path".into());
        }

        total = total
            .checked_add(entry.size())
            .ok_or("Archive size overflow")?;

        if total > 64 * 1024 * 1024 {
            return Err("Archive exceeds extraction limit".into());
        }

        let output = destination.join(&relative);

        if kind.is_dir() {
            fs::create_dir_all(&output)?;
        } else {
            if let Some(parent) = output.parent() {
                fs::create_dir_all(parent)?;
            }

            let mut file = File::options().write(true).create_new(true).open(&output)?;

            io::copy(&mut entry, &mut file)?;

            let mode = if relative == Path::new("bin/nocuda") {
                0o755
            } else {
                0o644
            };

            fs::set_permissions(&output, fs::Permissions::from_mode(mode))?;
        }
    }

    Ok(())
}

fn install() -> Result<PathBuf> {
    let (platform, archive_hash, binary_hash) = platform()?;
    let cache = cache_directory()?;
    let root = format!("nocuda-{VERSION}-{platform}");
    let destination = cache.join(&root);

    if valid_install(&destination, binary_hash) {
        return Ok(destination);
    }

    if destination.exists() {
        return Err(format!(
            "Invalid cached installation: {}. Remove it before retrying.",
            destination.display()
        )
        .into());
    }

    let temporary = tempfile::Builder::new()
        .prefix(".install-")
        .tempdir_in(&cache)?;

    let archive = temporary.path().join("release.tar.gz");
    let staging = temporary.path().join("distribution");

    fs::create_dir(&staging)?;

    let url = format!("{REPOSITORY}/releases/download/v{VERSION}/{root}.tar.gz");

    eprintln!("Downloading noCUDA {VERSION} for {platform}");

    let status = Command::new("curl")
        .args([
            "--disable",
            "--fail",
            "--silent",
            "--show-error",
            "--location",
            "--proto",
            "=https",
            "--proto-redir",
            "=https",
            "--connect-timeout",
            "30",
            "--max-time",
            "300",
            "--max-filesize",
            "67108864",
            "--output",
        ])
        .arg(&archive)
        .arg(&url)
        .status()?;

    if !status.success() {
        return Err("noCUDA download failed".into());
    }

    if hash_file(&archive)? != archive_hash {
        return Err("Release archive SHA-256 mismatch".into());
    }

    unpack(&archive, &staging, &root)?;

    if !valid_install(&staging, binary_hash) {
        return Err("Extracted distribution validation failed".into());
    }

    match fs::rename(&staging, &destination) {
        Ok(()) => {}
        Err(_) if valid_install(&destination, binary_hash) => {}
        Err(error) => return Err(error.into()),
    }

    Ok(destination)
}

fn run() -> Result<()> {
    let distribution = install()?;
    let args: Vec<_> = std::env::args_os().skip(1).collect();

    if args.len() == 1 && args[0] == "--distribution-licenses" {
        println!("{}", distribution.display());
        return Ok(());
    }

    let error = Command::new(distribution.join("bin/nocuda"))
        .args(args)
        .exec();

    Err(error.into())
}

fn main() {
    if let Err(error) = run() {
        eprintln!("nocuda launcher: {error}");
        std::process::exit(1);
    }
}

// Z13_DISTRIBUTION_UNIT_TESTS

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sha256_known_vector() {
        let directory = tempfile::tempdir().unwrap();
        let file = directory.path().join("test");

        fs::write(&file, b"abc").unwrap();

        assert_eq!(
            hash_file(&file).unwrap(),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
    }

    #[test]
    fn missing_install_is_rejected() {
        let directory = tempfile::tempdir().unwrap();

        assert!(!valid_install(
            directory.path(),
            release::MACOS_ARM64_BINARY
        ));
    }

    #[test]
    fn incorrect_archive_root_is_rejected() {
        let directory = tempfile::tempdir().unwrap();
        let archive = directory.path().join("bad.tar.gz");
        let output = directory.path().join("output");

        fs::create_dir(&output).unwrap();

        let encoder = flate2::write::GzEncoder::new(
            File::create(&archive).unwrap(),
            flate2::Compression::default(),
        );

        let mut builder = tar::Builder::new(encoder);

        let mut header = tar::Header::new_gnu();
        header.set_size(3);
        header.set_mode(0o644);
        header.set_cksum();

        builder
            .append_data(&mut header, "incorrect-root/file", &b"abc"[..])
            .unwrap();

        builder.into_inner().unwrap().finish().unwrap();

        assert!(unpack(&archive, &output, "expected-root").is_err());
    }

    #[test]
    fn archive_symlink_is_rejected() {
        let directory = tempfile::tempdir().unwrap();
        let archive = directory.path().join("bad.tar.gz");
        let output = directory.path().join("output");

        fs::create_dir(&output).unwrap();

        let encoder = flate2::write::GzEncoder::new(
            File::create(&archive).unwrap(),
            flate2::Compression::default(),
        );

        let mut builder = tar::Builder::new(encoder);

        let mut header = tar::Header::new_gnu();
        header.set_entry_type(tar::EntryType::Symlink);
        header.set_size(0);
        header.set_mode(0o777);

        builder
            .append_link(&mut header, "expected-root/link", "/etc/passwd")
            .unwrap();

        builder.into_inner().unwrap().finish().unwrap();

        assert!(unpack(&archive, &output, "expected-root").is_err());

        assert!(!output.join("link").exists());
    }
}
