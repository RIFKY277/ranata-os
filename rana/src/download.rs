// Parallel package downloader — multi-threaded HTTP fetching
// Uses reqwest + tokio for concurrent downloads with progress tracking

use crate::package::Package;
use anyhow::Result;
use futures::stream::{self, StreamExt};
use indicatif::{MultiProgress, ProgressBar, ProgressStyle};
use std::path::{Path, PathBuf};
use std::sync::Arc;

/// Maximum concurrent downloads
const MAX_CONCURRENT: usize = 8;

/// Download packages in parallel with progress bars
pub async fn fetch_packages(packages: &[Package]) -> Result<()> {
    if packages.is_empty() {
        return Ok(());
    }

    let cache_dir = get_cache_dir();
    std::fs::create_dir_all(&cache_dir)?;

    let multi = MultiProgress::new();
    let client = Arc::new(
        reqwest::Client::builder()
            .user_agent("rana/0.1.0")
            .timeout(std::time::Duration::from_secs(300))
            .build()?,
    );

    let tasks: Vec<_> = packages
        .iter()
        .map(|pkg| {
            let client = client.clone();
            let cache_dir = cache_dir.clone();
            let multi = multi.clone();
            let pkg = pkg.clone();
            tokio::spawn(async move { download_package(&client, &pkg, &cache_dir, &multi).await })
        })
        .collect();

    // Limit concurrency
    let mut stream = stream::iter(tasks).buffer_unordered(MAX_CONCURRENT);
    while let Some(result) = stream.next().await {
        result??;
    }

    Ok(())
}

async fn download_package(
    client: &reqwest::Client,
    pkg: &Package,
    cache_dir: &Path,
    multi: &MultiProgress,
) -> Result<()> {
    let filename = format!("{}-{}-x86_64.pkg.tar.zst", pkg.name, pkg.version);
    let output_path = cache_dir.join(&filename);

    // Skip if already cached
    if output_path.exists() {
        let bar = multi.add(ProgressBar::new(0));
        bar.set_style(pkg_style());
        bar.set_message(format!("{} (cached)", pkg.name));
        bar.finish();
        return Ok(());
    }

    let url = format!("{}/{}", pkg.url.trim_end_matches('/'), filename);

    let response = client.get(&url).send().await?;
    let total_size = response.content_length().unwrap_or(pkg.size);

    let bar = multi.add(ProgressBar::new(total_size));
    bar.set_style(pkg_style());
    bar.set_message(pkg.name.clone());

    let mut file = tokio::fs::File::create(&output_path).await?;
    let mut downloaded: u64 = 0;
    let mut stream = response.bytes_stream();

    use futures::StreamExt;
    while let Some(chunk) = stream.next().await {
        let chunk = chunk?;
        tokio::io::AsyncWriteExt::write_all(&mut file, &chunk).await?;
        downloaded += chunk.len() as u64;
        bar.set_position(downloaded);
    }

    bar.finish_with_message(format!("{} ✓", pkg.name));
    Ok(())
}

fn pkg_style() -> ProgressStyle {
    ProgressStyle::with_template(
        "{msg:>20} {bar:40.cyan/blue} {bytes:>8}/{total_bytes:8} {bytes_per_sec:>12}",
    )
    .unwrap()
    .progress_chars("━╸ ")
}

fn get_cache_dir() -> PathBuf {
    // Follow XDG spec
    if let Ok(dir) = std::env::var("XDG_CACHE_HOME") {
        PathBuf::from(dir).join("rana/pkg")
    } else {
        dirs::cache_dir()
            .unwrap_or_else(|| PathBuf::from("/var/cache"))
            .join("rana/pkg")
    }
}
