{ inputs, ... }:

let
  raspberrypi = inputs.nixos-raspberrypi;

  board =
    model:
    { lib, pkgs, ... }:
    let
      toolsInt128Types = rec {
        name = "tools-add-128-bit-integer-types-for-aarch64";
        patch = pkgs.fetchpatch {
          name = name + ".patch";
          url = "https://github.com/torvalds/linux/commit/10a47fb67340bca274276faf855d7d460afd9a7a.patch";
          hash = "sha256-w6ZnvodW2kS3bqtZVvVN5qDt1Zc7fJvnywki3MBsER0=";
        };
      };
    in
    {
      imports = [
        raspberrypi.lib.inject-overlays
        raspberrypi.nixosModules."raspberry-pi-${model}".base
        raspberrypi.nixosModules.sd-image
      ];

      _module.args.nixos-raspberrypi = raspberrypi;

      boot.kernelPackages = lib.mkOverride 900 (
        pkgs."linuxPackages_rpi${model}".extend (
          _: prev: {
            kernel = prev.kernel.override (args: {
              kernelPatches = args.kernelPatches ++ [ toolsInt128Types ];
            });
          }
        )
      );
      boot.loader.raspberry-pi.firmwarePackage = lib.mkOverride 900 pkgs.raspberrypifw;
      boot.supportedFilesystems.zfs = false;

      environment.systemPackages = [ pkgs.raspberrypi-eeprom ];
    };
in
{
  hardware = {
    raspberry-pi-4 = board "4";
    raspberry-pi-5 = board "5";
  };
}
