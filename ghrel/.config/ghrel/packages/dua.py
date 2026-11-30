import subprocess

pkg = "Byron/dua-cli"
asset = {
    "linux-x86_64": "dua-v*-x86_64-unknown-linux-musl.tar.gz",
    "darwin-arm64": "dua-v*-aarch64-apple-darwin.tar.gz",
}
binary = {
    "linux-x86_64": "dua-v*-x86_64-unknown-linux-musl/dua",
    "darwin-arm64": "dua-v*-aarch64-apple-darwin/dua",
}


def ghrel_verify(*, version: str, bin_name: str):
    result = subprocess.run([bin_name, "--version"], capture_output=True, text=True, check=True)
    assert result.stdout.strip() == f"dua {version.removeprefix('v')}"
