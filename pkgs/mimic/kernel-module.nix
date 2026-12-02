{
  stdenv,
  callPackage,
  kernel,
  kernelModuleMakeFlags,
}:
let
  mimic = callPackage ./default.nix { };
  kernelBuild = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation {
  pname = "mimic-kernel-module";
  inherit (mimic) src version;

  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [
    "pic"
    "format"
  ];
  enableParallelBuilding = true;

  preBuild = ''
    makeFlagsArray+=("M=$PWD/kmod")
  '';

  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    kernelBuild
    "SYSTEM_BUILD_DIR=${kernelBuild}"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "CHECKSUM_HACK=kfunc"
  ];
  buildFlags = [ "modules" ];
  installTargets = [ "modules_install" ];

  postBuild = ''
    # Kbuild can silently skip BTF generation. Check before modules_install
    # compresses the module, since kfunc registration requires BTF at runtime.
    $READELF -SW kmod/mimic.ko | grep -q ' \.BTF '
  '';

  meta = {
    inherit (mimic.meta) description homepage license platforms;
  };
}
