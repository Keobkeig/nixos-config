{
  flake.modules.nixos.security-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        binwalk
        hexyl
        sherlock
        nmap
        tcpdump
        john
        hashcat
        gobuster
        ffuf
        radare2
      ];
    };

  flake.modules.nixos.security-tools-gui =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wireshark
        ghidra
      ];
    };
}
