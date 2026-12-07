# Rust toolchain from nixpkgs (system-wide); per-project toolchains can still come from dev shells
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    gcc # linker used by rustc
  ];

  # lets rust-analyzer find the standard library sources
  environment.variables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
}
