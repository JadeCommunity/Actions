{ pkgs, ... }: {
  tasks."example:hello" = {
    exec = "echo Hello from devenv";
  };
}
