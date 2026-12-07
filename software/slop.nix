# AI tooling: claude-code, plus an optional local coding LLM.
#
# Local LLM (my.llm.enable): Qwen3-Coder-30B-A3B served through llama.cpp's OpenAI-compatible
# API on the iGPU (Vulkan). The Intel NPU cannot run this model (MoE, 30B); for the NPU there
# is a separate experimental dense-model helper (my.llm.npu.enable).
{ config, lib, pkgs, ... }:

let
  cfg = config.my.llm;

  model = pkgs.fetchurl {
    name = "Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf";
    url = "https://huggingface.co/unsloth/Qwen3-Coder-30B-A3B-Instruct-GGUF/resolve/main/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf";
    hash = "sha256-+tw+X41Cv36JSnhbBQguR9ruTfJmgDiYF+IJMFbwiK0=";
  };

  npuPython = pkgs.python3.withPackages (ps: [ ps.openvino-genai ]);

  # usage: qwen-npu "prompt" [model-dir]; model-dir defaults to ~/models/Qwen3-8B-int4-cw-ov
  # (download with: hf download OpenVINO/Qwen3-8B-int4-cw-ov --local-dir <dir>)
  qwenNpu = pkgs.writeShellScriptBin "qwen-npu" ''
    exec ${npuPython}/bin/python - "$@" <<'PY'
    import sys, os
    import openvino_genai as ov
    prompt = sys.argv[1]
    path = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser("~/models/Qwen3-8B-int4-cw-ov")
    pipe = ov.LLMPipeline(path, "NPU")
    print(pipe.generate(prompt, max_new_tokens=512))
    PY
  '';
in
{
  options.my.llm = {
    enable = lib.mkEnableOption "local Qwen3-Coder server (llama.cpp, Vulkan)";
    port = lib.mkOption {
      type = lib.types.port;
      default = 8012;
      description = "Port of the OpenAI-compatible API (bound to localhost).";
    };
    autostart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Start at boot. Off by default: the model takes ~19 GB of RAM; use `systemctl start llama-cpp`.";
    };
    npu.enable = lib.mkEnableOption "experimental OpenVINO NPU helper (dense Qwen3 models only)";
  };

  config = lib.mkMerge [
    { environment.systemPackages = with pkgs; [ claude-code ]; }

    (lib.mkIf cfg.enable {
      services.llama-cpp = {
        enable = true;
        package = pkgs.llama-cpp-vulkan;
        settings = {
          model = "${model}";
          host = "127.0.0.1";
          port = cfg.port;
          alias = "qwen3-coder";
          n-gpu-layers = 99;
          ctx-size = 32768;
          jinja = true;
          flash-attn = "on";
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
        };
      };

      systemd.services.llama-cpp = {
        wantedBy = lib.mkForce (lib.optional cfg.autostart "multi-user.target");
        serviceConfig = {
          SupplementaryGroups = [ "render" "video" ];
          # Mesa's Vulkan driver needs executable memory for its shader JIT
          MemoryDenyWriteExecute = lib.mkForce false;
        };
      };
    })

    (lib.mkIf cfg.npu.enable {
      environment.systemPackages = [ qwenNpu ];
    })
  ];
}
