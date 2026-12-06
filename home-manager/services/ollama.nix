{ pkgs, ... }:
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;

    environmentVariables = {
      OLLAMA_NO_CLOUD = "1";
    };
  };
}
